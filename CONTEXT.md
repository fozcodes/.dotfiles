# Terms

This file defines the terms of this repository. Use these terms in code, documents, and
messages. After each definition, the file lists words that you must not use for the
term.

## Configuration

**Managed configuration**:
A file in this repository that Home Manager connects to the home directory. The
connection is a link or a merge.
_Avoid_: copied configuration, deployed copy

**Link**:
A pointer from a path in the home directory to a file in `programs/`.
_Avoid_: symlink, live link

**Merged configuration**:
A normal file in the home directory that a program also changes. `apply.sh` writes the
values from this repository to it.
_Avoid_: synced file

**Apply**:
To build the configuration and change the home directory to match it. `apply.sh` does
this.
_Avoid_: deploy, switch, activate

**Generation**:
A full version of the links and tools. Home Manager records one each time that you
apply a change.
_Avoid_: snapshot, release

**Conflict**:
A file that Home Manager did not make, at a path that it needs.
_Avoid_: collision, unmanaged target

## Computers

**Use**:
The purpose of a computer. A workstation has a desktop. A server does not.
_Avoid_: role, profile, environment

**Feature**:
An optional behavior that you turn on for one computer in `machine.toml`.
_Avoid_: flag, plugin

**Company app**:
An app that a company installs and updates on a computer. Nix does not install it on
that computer.
_Avoid_: managed app

## Files that are not in Git

**Private file**:
A file in this repository that Git ignores, because it must not be public.
_Avoid_: secret, local file

**Overrides file**:
A file that Git ignores and that has values for one computer. Its name ends in
`.overrides.json`.
_Avoid_: local configuration

## Software from other people

**Custom package**:
A file in `packages/custom/` that tells Nix how to install a tool. Nix does not have its
own package for the tool, or that package is not correct for us.
_Avoid_: overlay, derivation

**Vendor dependency**:
Code from other people at a fixed version, for example a Git submodule. It stays at that
version until the user asks for an update.
_Avoid_: local code
