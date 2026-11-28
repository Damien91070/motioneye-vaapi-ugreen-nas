# Changelog

## 1.0.0 — 2026-11-28

- Initial Intel VAAPI image for MotionEye on Ugreen NAS.
- Pin upstream image digest and install Intel iHD driver and vainfo.
- Generic Compose / Portainer deployment and GHCR automation.
- Document validation, backup, rollback and limitations.

The original deployment was tested with Intel Gen12, MotionEye 0.44.0, Motion 4.7.1 and iHD 25.2.3. The clean image requires independent build and runtime validation. No energy-saving guarantee.
