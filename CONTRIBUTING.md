# CONTRIBUTING

This is a repository of personalized configurations, intended to maximize efficiency for personal workflows. The product goal is simple: provide a means for quick and portable configuration of host machines, to allow more ergonomic, development-focused shortcuts to be setup.

## Mental Model

There are several aspects to this bootstrapping design:

1.  The configuration itself.

    All configuration lives in `config/`, although not all configuration intends to be active at any given time.
    
    This directory is symlinked into `$XDG_CONFIG_HOME/devtools`, and is expected that any other installed configuration can reference that directory too. This was designed so as not to clobber over existing service configuration.

2.  Initial setup scripts

    When setting up a host for the first time, a TUI will guide the user through a variety of different options to configure and install. For example, machines that do not expect to do golang development should not install the golang compiler.    

3.  Keeping configuration in sync over time

    There are several different layers of configuration, all of which co-exist together:
        1.  `master` branch: canonical developer tools
        2.  `dev/*` branch:  bleeding edge functionality, not ready to be merged
        3.  host-specific:   private configurations for specific hosts

## Testing

```bash
$ bin/test-profile minimal tests/minimal.sh
```

Overview:
    - Uses a Docker container with simulated host dependencies
    - Bind-mounts repository (read-only) into container (`~/devtools`) for fast iteration
    - Runs setup script within container, and relinquishes control over to user.
        - If test script is passed in, will run test script.
        - Can also be interactive.
