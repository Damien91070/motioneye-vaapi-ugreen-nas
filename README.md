# MotionEye VAAPI for Ugreen NAS

A Docker image adding Intel iHD VA-API hardware decoding support to [motionEye](https://github.com/motioneye-project/motioneye), targeting Intel-based NAS systems such as Ugreen running Debian 13 / OpenMediaVault 8. Unofficial community project.

## Features and validation

- Upstream image pinned by SHA-256 digest.
- Intel media driver and vainfo installed at build time.
- Linux amd64, Docker Compose and Portainer.
- Source installation tested with Intel Gen12, MotionEye 0.44.0, Motion 4.7.1 and iHD 25.2.3. Both live views and recordings worked.
- GHCR image `1.0.0` successfully built, deployed and validated in production on 2026-11-28. Hardware decoding does not guarantee energy savings.

## Production validation — 1.0.0

Validated on a Ugreen DXP6800 Pro running Debian 13 / OpenMediaVault 8 with Portainer and Intel Alder Lake-P Gen12 graphics:

- GitHub Actions build and GHCR publication successful.
- Clean image deployed with Intel iHD 25.2.3 and VA-API 1.22 (libva 2.22.0).
- H.264 and HEVC hardware decoding profiles exposed by vainfo; driver initialization successful.
- VAAPI configured on both cameras; GPU Video engine activity attributed to Motion observed.
- Both live camera views, new recordings, existing recordings and custom PTZ controls confirmed working by the operator.
- Existing persistent mounts and camera configuration retained; no manual driver installation required.

This validation applies to the tested deployment, not every camera or future rebuild. Whole-NAS energy savings have not been established.

## Installation

Check the [Actions build](https://github.com/Damien91070/motioneye-vaapi-ugreen-nas/actions) before deployment. The package must be public for anonymous pulls; public repository visibility alone does not guarantee this.

Image:

```yaml
image: ghcr.io/damien91070/motioneye-vaapi-ugreen-nas:1.0.0
```

For an existing Portainer stack, back up configuration and media, then replace only the image reference. Keep all existing ports, mounts, device access, resource limits and custom PTZ bind mounts.

For a new installation, copy docker-compose.example.yml and .env.example to a local directory, rename the latter to .env and set real configuration and media directories. Check numeric GPU group IDs:

```bash
stat -c '%g %n' /dev/dri/renderD128 /dev/dri/card0
docker compose -f docker-compose.example.yml up -d
```

The example maps /dev/dri and uses no privileged mode. Adapt group IDs to your host. Never commit actual camera configuration, credentials or private addresses.

## Enable and verify VAAPI

```bash
docker exec motioneye vainfo --display drm --device /dev/dri/renderD128
```

Look for va_openDriver() returns 0 and H.264 / HEVC VAEntrypointVLD profiles. On supported Motion versions, an example camera setting is:

```text
netcam_params keepalive = off,tolerant_check = on,rtsp_transport = tcp,decoder = vaapi
```

Preserve existing camera-specific RTSP settings (TCP or UDP), back up configuration before editing, and restart MotionEye. Verify:

```bash
docker exec motioneye sh -c 'grep "^netcam_params " /etc/motioneye/camera-*.conf'
docker exec motioneye tail -n 50 /var/log/motion.log
docker stats --no-stream motioneye
sudo intel_gpu_top
```

A successful vainfo proves driver initialization, not hardware decoding of every camera. Check live images, recorded files and Video engine activity attributed to motion. Camera firmware or malformed HEVC streams may cause decoding errors; H.264 worked better on one source camera. Camera firmware modifications are not included.

## Custom PTZ interface

Keep your existing custom JavaScript bind mount. The example includes a commented destination for the tested Python 3.13 image. This file is not bundled. Verify the destination after upstream upgrades.

## Local build

```bash
docker build --platform linux/amd64 -t motioneye-vaapi:local .
```

## Backup and rollback

```bash
docker commit motioneye motioneye-vaapi:backup
docker save motioneye-vaapi:backup | gzip > /root/motioneye-vaapi-backup.tar.gz
chmod 600 /root/motioneye-vaapi-backup.tar.gz
sha256sum /root/motioneye-vaapi-backup.tar.gz > /root/motioneye-vaapi-backup.tar.gz.sha256
docker load -i /root/motioneye-vaapi-backup.tar.gz
```

The image snapshot does not contain bind-mounted configuration or recordings. Back these up separately, including custom PTZ scripts and stack configuration. Do not publish committed snapshots: they may contain sensitive residual files. To roll back, restore the previous image reference in Portainer and redeploy with unchanged mounts. Disable forced pulling for a local backup image.

## Automated builds

GitHub Actions builds on relevant main-branch changes, manual dispatch and weekly schedules. The image is published to GHCR using GITHUB_TOKEN with packages: write. Tags latest and 1.0.0 are mutable; pin the published digest for immutable deployment. The upstream digest stays fixed until deliberately changed. APT dependencies can change, so scheduled rebuilds are not bit-for-bit reproducible. A successful CI build does not test physical GPU access.

## Energy consumption

Compare wall power with and without VAAPI under equivalent workloads. CPU RAPL samples alone cannot establish whole-NAS savings. No guaranteed reduction is claimed.
