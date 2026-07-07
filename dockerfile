# ---- Base image with uv pre-installed ----
FROM ghcr.io/astral-sh/uv:python3.12-bookworm-slim

# Environment tuning
ENV UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

# Copy dependency files first (better layer caching)
COPY pyproject.toml uv.lock ./

# Install dependencies only (not the project itself yet)
RUN uv sync --frozen --no-install-project --no-dev

# Copy the rest of the app
COPY . .

# Now install the project itself
RUN uv sync --frozen --no-dev

# Make uv-managed venv the default python
ENV PATH="/app/.venv/bin:$PATH"

EXPOSE 8000

CMD ["gunicorn", "cashou_ops.wsgi:application", "--bind", "0.0.0.0:8000", "--workers", "3"]