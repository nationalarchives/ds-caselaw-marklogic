# Sets up a local MarkLogic. Other projects build this from a release.
FROM gradle:9.8.2-jdk17@sha256:55af4a989cc9188c19668b32e52bbd2a0c801da3b849a6e8f5a25e2134845bf5

RUN apt-get update && apt-get install --no-install-recommends -y python3-requests \
  && rm -rf /var/lib/apt/lists/* \
  && install -d -o gradle -g gradle /opt/gradle-home /setup

# The base image's Gradle home is a volume, so downloads there wouldn't be kept
ENV GRADLE_USER_HOME=/opt/gradle-home

USER gradle
WORKDIR /setup

COPY build.gradle gradle.properties gradle-development.properties ./
RUN gradle --no-daemon mlPrepareBundles

COPY src src
COPY development_scripts development_scripts

CMD ["development_scripts/setup_local"]
