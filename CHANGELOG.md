# Changelog

## 1.0.0 — 2026-11-28

- Initial Intel VAAPI image for MotionEye on Ugreen NAS.
- Pin upstream image digest and install Intel iHD driver and vainfo.
- Generic Compose / Portainer deployment and GHCR automation.
- Document validation, backup, rollback and limitations.

### Production validation — 2026-11-28

- GitHub Actions build and GHCR publication successful; image `1.0.0` deployed through Portainer on Ugreen DXP6800 Pro (Debian 13 / OMV 8).
- Intel Gen12 GPU, MotionEye 0.44.0, Motion 4.7.1, Intel iHD 25.2.3 and VA-API 1.22 validated in the tested deployment.
- VAAPI initialization and Motion GPU Video engine activity confirmed.
- Both camera live views, new and existing recordings, and custom PTZ controls confirmed working by the operator.
- Persistent configuration retained without manual driver installation.

Production validation is specific to this tested deployment. No energy-saving guarantee.
