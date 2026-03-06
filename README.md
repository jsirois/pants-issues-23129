# Demonstrate fixes for https://github.com/pantsbuild/pants/issues/23129

There were two bugs discovered here:
1. The `scie-pants` `tools.pex` is not built with `--no-strip-pex-env` - it should be.
2. The `scie-pants` `tools.pex` `scie_pants/install_pants.py` impementation of installing Pants
   from a Pants PEX has a bug setting the `PEX_TOOLS=1` env var for a subprocess, wiping out all
   other ambient env vars.

The `patch-scie-pants.sh` script fixes both these bugs [^1].

To test:
```console
# Build the test rig image that patches scie-pants with 2 fixes:
:; docker build . -t pants-issues-23129

# Run the patched pants and observe no ~/.cache leaks:
:; docker run --rm -it pants-issues-23129 bash -c 'file $(realpath $(which pants)); pants -V; ls -l ~/.cache; ls -l /tmp/root'
/tmp/scie-pants-split/scie-pants: ELF 64-bit LSB pie executable, x86-64, version 1 (SYSV), static-pie linked, stripped
Bootstrapping Pants 2.31.0
Installing pantsbuild.pants==2.31.0 into a virtual environment at /tmp/root/nce/464024974c77414a8c972b4ffd3a4d70cfd4c8eabf6c79aba80a60c52d6d6522/bindings/venvs/2.31.0
New virtual environment successfully created at /tmp/root/nce/464024974c77414a8c972b4ffd3a4d70cfd4c8eabf6c79aba80a60c52d6d6522/bindings/venvs/2.31.0
19:24:37.97 [INFO] Initializing scheduler...
19:24:38.07 [INFO] Scheduler initialized.
2.31.0
ls: cannot access '/root/.cache': No such file or directory
total 8
drwxr-xr-x 8 root root 4096 Mar  6 19:24 nce
drwxr-xr-x 3 root root 4096 Mar  6 19:24 pants
```

[^1]: It may seem strange that you can patch `scie-pants` since it's a ntive binary (see `file`
      output above). Scies were designed to support this, you can split them into their component
      files and then unsplit them using the scie-jump binary. Likewise, PEX files are just zips
      with a shebang prefix; so they can be unzipped and re-assembled.

