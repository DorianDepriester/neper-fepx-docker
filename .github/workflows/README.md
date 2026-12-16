# Workflows

Automation of the build and publication pipeline for the Docker image
`depriester/neper-fepx`.

## Overview

Two complementary workflows:

```
             +----------------------------------------------+
             |  build.yml (nightly cron or manual)          |
             |                                              |
  upstream   |  1. check    : latest upstream releases      |
  releases ->|  2. test     : calls ci.yml                  |
             |  3. build    : push to Docker Hub (if OK)    |
             +----------------------------------------------+
                              |
                              v
             +----------------------------------------------+
             |  ci.yml                                      |
             |  image build + run of test/test.sh           |
             +----------------------------------------------+
```

## `ci.yml` - integration test

**Triggers:** every push, every pull request, and internal call from
`build.yml`.

**Steps:**

1. Build the local image (`docker build`);
2. Run [`test/test.sh`](../test/test.sh) inside a container, with the
   test sources mounted read-only and a fresh working directory;
3. Upload the generated images as artifacts (even on failure, for
   diagnosis).

The `test.sh` script itself checks that all expected output files are
present and non-empty, and exits with an error otherwise: the workflow
therefore contains no additional verification logic.

## `build.yml` - automatic build and publication

**Triggers:**

- `schedule`: every night at 6 AM UTC;
- `workflow_dispatch`: manual, with selectable Neper and FEPX versions
  (*Actions -> Build and push image -> Run workflow*).

**Jobs:**

1. **`check`** - queries the GitHub API for the latest releases of
   [Neper](https://github.com/neperfepx/neper) and
   [FEPX](https://github.com/neperfepx/FEPX), and the Docker Hub API for
   the list of already-published tags. If this version pair has never
   been pushed, the pipeline continues; otherwise, there is nothing to
   do.

   No state is stored anywhere: Docker Hub acts as the memory
   (a published tag = an already-built version).

2. **`test`** - calls `ci.yml` on the image built from the new versions.
   On failure, the pipeline stops and **nothing is published**.

3. **`build`** - Docker Hub login, then push of two tags:

   - `latest`: always updated;
   - `<neper>-<fepx>` (e.g. `7.0.1-3.0.0`): version tag, never
     overwritten.

## Required secrets

Under `Settings -> Secrets and variables -> Actions`:

| Secret             | Description                                   |
|--------------------|-----------------------------------------------|
| `DOCKERHUB_USERNAME` | Docker Hub username                         |
| `DOCKERHUB_TOKEN`    | Docker Hub access token (Read/Write rights) |

## Troubleshooting

- `check` job fails: check the GitHub/Docker Hub API responses
  (possible rate limiting);
- `test` job fails: check the `test.sh` log (missing files are listed
  there) and the artifact images; an upstream release may have changed
  the source tree, in which case the `Dockerfile` needs to be adapted;
- `build` job fails: check the Docker Hub secrets.
