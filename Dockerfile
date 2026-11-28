FROM motioneyeproject/motioneye@sha256:7da31d62e6c46ee8b61280f872801e429ec6f3db81bb23aca11c83863939cade
USER root
RUN apt-get update \
    && apt-get install -y --no-install-recommends intel-media-va-driver vainfo \
    && rm -rf /var/lib/apt/lists/*
ENV LIBVA_DRIVER_NAME=iHD
