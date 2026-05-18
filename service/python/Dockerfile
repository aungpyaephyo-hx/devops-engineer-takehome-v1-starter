# TODO (candidate): replace this stub with a real multi-stage Dockerfile.
#
# Requirements from the brief:
#   - Multi-stage (one stage to install deps + compile if needed, one runtime stage).
#   - Distroless or slim base for the runtime stage.
#   - Runs as NON-ROOT UID (e.g. `USER 10001:10001`).
#   - HEALTHCHECK instruction wired to /healthz.
#   - Final image ≤ 200 MB.
#   - Pinned base image (specific version OR digest).
#
# Reference what NOT to do: ../../Dockerfile.example (single-stage, root, no HEALTHCHECK).
#
# After you write this, delete the project-root Dockerfile.example.

FROM python:3.11-slim
WORKDIR /app
COPY . .
RUN pip install --no-cache-dir -r requirements.txt
CMD ["python", "app.py"]
