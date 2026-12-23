# Container image for the Free Claude Code proxy.
# Build:  docker build -t free-claude-code:local .
FROM python:3.14-slim

RUN pip install --no-cache-dir uv

# The version comes from git tags (hatch-vcs), but .git is not in the build context.
# Pass the real one with --build-arg FCC_VERSION=<x.y.z>.
ARG FCC_VERSION=0.0.0
ENV SETUPTOOLS_SCM_PRETEND_VERSION=${FCC_VERSION}

WORKDIR /app
COPY . .
# uv installs the interpreter and dependencies pinned in pyproject.toml / uv.lock
RUN uv sync --frozen --no-dev

# Settings and provider keys live in $HOME/.fcc/.env, keep $HOME on a volume
ENV HOME=/data \
    HOST=0.0.0.0
VOLUME /data
EXPOSE 8082

CMD ["uv", "run", "--no-dev", "fcc-server"]
