# Dockerfile to build installer for CoverAgent
FROM python:3.12-bookworm

WORKDIR /app

# Install UV package manager
RUN pip install uv

# Copy all files
COPY . .

# Install required packages
RUN make setup-installer
RUN uv sync --dev

# Run the make installer as a CMD
CMD ["make", "installer"]
