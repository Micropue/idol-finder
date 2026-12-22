FROM gradle:9.9.4-jdk21 AS build

USER root
WORKDIR /home/gradle/project
RUN chown gradle:gradle /home/gradle/project
USER gradle

COPY --chown=gradle:gradle settings.gradle.kts build.gradle.kts gradle.properties ./

RUN gradle --no-daemon dependencies

COPY --chown=gradle:gradle src ./src
RUN gradle --no-daemon installDist

FROM eclipse-temurin:21-jre

RUN groupadd --system app && useradd --system --gid app --create-home app

WORKDIR /app
COPY --from=build --chown=app:app /home/gradle/project/build/install/idol-finder-backend ./

USER app
EXPOSE 7070

ENTRYPOINT ["/app/bin/idol-finder-backend"]

