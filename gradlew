#!/bin/sh
# Gradle wrapper launcher. Android Studio can import this Flutter project directly.
# For command-line Gradle builds, generate/download the Gradle wrapper with your
# installed Gradle version if gradle-wrapper.jar is not present.
APP_HOME=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
exec java -classpath "$APP_HOME/gradle/wrapper/gradle-wrapper.jar" org.gradle.wrapper.GradleWrapperMain "$@"
