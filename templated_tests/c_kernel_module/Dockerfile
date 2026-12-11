FROM python:3

# Install build tools and coverage reporting tools
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y gcc make lcov
RUN pip install lcov_cobertura

# Set up the project directory
WORKDIR /app
COPY . /app
