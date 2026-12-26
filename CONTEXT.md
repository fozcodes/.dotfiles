# Dotfiles

This repository is the managed source for a personal computing environment. Its language distinguishes live configuration, private state, computer settings, and the programs that consume configuration.

## Configuration

**Managed configuration**:
Tracked configuration deployed to a home path by Home Manager, which can use live links or store-backed snapshots.
_Avoid_: copied configuration, deployed copy

**Deployment reconciliation**:
The Home Manager operation that creates or removes managed links after the managed file set changes.
_Avoid_: ordinary edit, configuration reload

**Repository-only documentation**:
Tracked documentation that explains this repository but does not deploy into the home environment.
_Avoid_: managed configuration

**Configuration consumer**:
The program that reads a configuration domain and therefore owns its behavior.
_Avoid_: repository owner, file owner

## Portability and boundaries

**Machine settings**:
The use and features of the computer that holds this clone, in the ignored `machine.toml` file. The repository does not name real computers.
_Avoid_: machine table, host list, platform branch

**Use**:
What a computer is for: a workstation has a desktop, and a server does not. The operating system and the use together make a use case, such as Linux server.
_Avoid_: role, profile, environment

**Feature**:
An optional module that a computer turns on in its machine settings.
_Avoid_: flag, plugin

**Private local state**:
Credentials, personal machine paths, and runtime or user-specific data that stays outside tracked configuration.
_Avoid_: managed configuration, shared state

**Vendor dependency**:
Pinned external source, including a submodule, that remains unchanged unless its modification or revision update is requested.
_Avoid_: local configuration
