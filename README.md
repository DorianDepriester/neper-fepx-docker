# neper-fepx-docker
Recipe for building a Docker image for [Neper](https://neper.info/) and [FEPX](https://fepx.info/)

## Run the existing image interactively
The following command automatically downloads the image from [docker-hub](https://hub.docker.com/repository/docker/depriester/neper-fepx/general), then run it interactively:
```bash
docker run --rm -it -v "$PWD:/workspace" -w /workspace --user $(id -u):$(id -g) depriester/neper-fepx
```

If you want to execute a shell script within the Docker image, just run:
```bash
docker run --rm -v "$PWD:/workspace" -w /workspace --user $(id -u):$(id -g) depriester/neper-fepx bash my_script.sh
```

## Build the image
If you want to build your own image (for instance to include new commands), edit the file named `Dockerfile`, and:
```bash
cd <parent-directory of Dockerfile>
docker build -t my-neper-fepx .
```
then, you'd be able to run
```bash
docker run my-neper-fepx
```
or so.

You can check that everything goes well by running the ``test.sh`` script in test folder:
```bash
cd test
docker run --rm -v "$PWD:/workspace" -w /workspace --user $(id -u):$(id -g) my-neper-fepx bash test.sh
```

