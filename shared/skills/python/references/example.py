"""Running mean and standard deviation of batched observations."""

from __future__ import annotations

from dataclasses import dataclass
from typing import TYPE_CHECKING, Literal

import torch

if TYPE_CHECKING:
  from collections.abc import Iterable

_MIN_STD = 1e-6
"""Standard deviations at or below this value are replaced by 1.0 so a
constant channel is shifted without dividing by a number near zero."""


@dataclass(kw_only=True)
class RunningNormalizerCfg:
  """Configuration for RunningNormalizer."""

  dim: int
  """Width of one observation."""

  clip: float | None = 5.0
  """Normalized values are clamped to [-clip, clip]. None disables clamping."""

  update_mode: Literal["cumulative", "exponential"] = "cumulative"
  """cumulative weights every sample equally. exponential favors recent batches."""

  decay: float = 0.99
  """Share of old statistics kept at each update in exponential mode."""

  def __post_init__(self) -> None:
    if self.dim <= 0:
      raise ValueError(f"dim must be positive, got {self.dim}.")
    if self.clip is not None and self.clip <= 0.0:
      raise ValueError(f"clip must be positive or None, got {self.clip}.")
    if not 0.0 < self.decay < 1.0:
      raise ValueError(f"decay must be in (0, 1), got {self.decay}.")


def fit_normalizer(
  cfg: RunningNormalizerCfg,
  batches: Iterable[torch.Tensor],
  device: str = "cpu",
) -> RunningNormalizer:
  """Create a normalizer and update it across every batch.

  Args:
    cfg: Normalizer configuration specifying observation width and update mode.
    batches: Iterable of observation tensors, each of shape (..., cfg.dim).
    device: Target torch device for stored statistics.

  Returns:
    A RunningNormalizer updated with all provided batches.
  """
  normalizer = RunningNormalizer(cfg, device=device)
  for batch in batches:
    normalizer.update(batch.to(device))
  return normalizer


class RunningNormalizer:
  """Normalizes observations using running per-channel statistics.

  Call update() with each new batch before calling normalize(). Statistics are
  stored per channel (one mean and one variance for each of the dim columns).
  """

  def __init__(self, cfg: RunningNormalizerCfg, device: str = "cpu") -> None:
    self.cfg = cfg
    self.device = device
    self._count = 0
    self._mean = torch.zeros(cfg.dim, device=device)
    self._var = torch.ones(cfg.dim, device=device)

  # Properties.

  @property
  def mean(self) -> torch.Tensor:
    """Per-channel mean of shape (dim,)."""
    return self._mean

  @property
  def std(self) -> torch.Tensor:
    """Per-channel standard deviation of shape (dim,)."""
    std = self._var.sqrt()
    return torch.where(std > _MIN_STD, std, torch.ones_like(std))

  # Methods.

  def update(self, obs: torch.Tensor) -> None:
    """Fold a batch of observations into the running statistics.

    Args:
      obs: Observation tensor of shape (..., dim). All leading dimensions count
        as samples.
    """
    batch = self._flatten(obs)
    if batch.shape[0] == 0:
      return
    weight = self._batch_weight(batch.shape[0])
    delta = batch.mean(dim=0) - self._mean
    # Variance of two merged groups: weighted group variances plus mean spread.
    self._var = (
      (1.0 - weight) * self._var
      + weight * batch.var(dim=0, unbiased=False)
      + weight * (1.0 - weight) * delta**2
    )
    self._mean = self._mean + weight * delta
    self._count += batch.shape[0]

  def normalize(self, obs: torch.Tensor) -> torch.Tensor:
    """Normalize observations to zero mean and unit variance.

    Args:
      obs: Observation tensor of shape (..., dim).

    Returns:
      Normalized tensor with the same shape and device as obs, optionally
      clamped to [-cfg.clip, cfg.clip].
    """
    if self._count == 0:
      raise RuntimeError("normalize() called before update().")
    normalized = (obs - self._mean) / self.std
    if self.cfg.clip is None:
      return normalized
    return normalized.clamp(-self.cfg.clip, self.cfg.clip)

  # Private methods.

  def _flatten(self, obs: torch.Tensor) -> torch.Tensor:
    if obs.shape[-1] != self.cfg.dim:
      raise ValueError(
        f"Expected observations of width {self.cfg.dim}, got shape {tuple(obs.shape)}."
      )
    return obs.reshape(-1, self.cfg.dim)

  def _batch_weight(self, batch_size: int) -> float:
    """Compute the weight assigned to the incoming batch."""
    if self.cfg.update_mode == "exponential" and self._count > 0:
      return 1.0 - self.cfg.decay
    return batch_size / (self._count + batch_size)
