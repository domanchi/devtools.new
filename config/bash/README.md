# bash dotfiles

Installed in `~/.bash_profile` using:

```bash
# NOTE: Hard-coded path to avoid unset environment variables.
for FN in ~/.config/devtools/bash/modules/*.sh; do
    if [[ "$DEVTOOLS_DEBUG" == "1" ]]; then
        echo "Running '$FN'..."
    fi

    source "$FN"
done
```

The prefixed numbers were from one of my first iterations of this repository; its meaning long forgotten. However, from what I could infer, it goes something like:

-   1.  Directives that are needed before anything else.
        No dependencies. Sets up clean slate.

-   2.  Functionality that could be useful to non-interactive sessions.
        Or configuration of vendor-based, command-line tooling.

-   3.  Setting up user-specific dependencies that are needed to
        configure any downstream modules.

...

-   8.  Conveniences for interactive sessions.

-   9.  Host specific configuration.
