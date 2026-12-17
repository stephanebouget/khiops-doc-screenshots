# Khiops GUI screenshot tests

This independent Maven project launches Khiops and generates documentation screenshots.
It needs a Khiops source checkout for the application build and the Iris and Adult test data.
The checkout is not modified by the tests except for build files and any output written by Khiops.

## Run locally

Requirements: Java 11+, Maven, a Khiops build with `MODL`, `MODL_Coclustering`
and its GUI JARs, and an unlocked desktop. Linux requires X11 and `wmctrl`.
On macOS, grant Accessibility, Automation and Screen Recording permissions to the terminal or IDE.

By default the source checkout is expected at `../khiops-fork-screenshots`.
From this project directory, run:

```sh
mvn test
```

For another checkout, specify its absolute path. The default executable and JAR paths
are derived from it using the Windows, macOS or Linux release build preset:

```sh
mvn test -Dkhiops.root=/path/to/khiops
```

You can also override the build paths independently:

```sh
mvn test -Dkhiops.root=/path/to/khiops \
  -Dkhiops.executable=/path/to/MODL -Dkhiops.jar.dir=/path/to/jars
```

`MODL_Coclustering` (or `MODL_Coclustering.exe`) must be next to `MODL`.
Use `-Dkhiops.scenario=/path/to/scenario.txt` to run a different scenario.
Screenshots are saved in `target/screenshots/images-khiops-guides/{khiops,coclustering}/`;
application output is in `target/modl-e2e.log` and `target/modl-coclustering-e2e.log`.
The tests use and restore the system clipboard and interact with desktop windows.

## Run in Podman

With Podman installed and running, from this project directory:

```sh
KHIOPS_ROOT=/path/to/khiops sh run-podman.sh
```

`KHIOPS_ROOT` defaults to `../khiops-fork-screenshots`. The container mounts both
projects, builds Khiops for Linux and runs the tests under Xvfb. The Khiops
checkout is mounted at `/workspace` so CMake's cached paths stay consistent.
Add `--skip-build` to reuse an existing Linux build. The Linux build is written
to the Khiops checkout.
