# sheen-gate

The test harness for the Sheen package, and nothing else.

It holds no source code. Each run downloads the package that is going to be sent, checks that
every file the program needs is inside it, installs it into an empty folder on a real Windows
machine, starts it, walks all eight screens through the real window, renders a six-second
synthetic clip through the real pipeline, and runs the install line twice - once into an empty
folder and once over an older version that already holds settings, a queue and models.

The clip in `tests/fixtures/` is a generated test pattern with tone bursts. It is not anyone's
recording.
