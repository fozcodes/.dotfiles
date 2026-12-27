# Instructions for agents in this repository

These instructions apply to changes in this repository. They do not apply to the
instructions for Claude, Pi, or OpenCode in `programs/`.

## Writing

- Before you write text, read and apply the
  [`simple-english`](https://github.com/AminBlg/SimpleEnglish) skill. Text includes
  documents, code comments, error messages, and commit messages.

## How the repository works

- To find where a change goes, read the table in `README.md`.
- To learn how the links, private files, and merged files work, read
  `docs/how-it-works.md`.
- The files in `programs/` are live. If you edit one, the program of the user changes
  immediately.
- Before you build, run `git add` on each new file. Nix reads only the files that Git
  tracks.
- Run `./apply.sh --check` to test a change. It does not change the computer.
- Before you run `./apply.sh`, get approval from the user.

## Public repository

- Everyone can read this repository. Never write the name of a real computer, a
  password, or a token in it.
- Put values for one computer in `machine.toml`. Git ignores that file.
- Use `$HOME` or a command to find a path. Never write a path that has a user name.
- If you find a secret or a path with a user name, tell the user. Do not correct it in
  the same change.

## Changes

- Make the smallest change that does the work. Follow the style of the program that
  reads the file.
- Use one branch for all computers. Put the differences in `computers/`.
- Put a rule for one tool beside that tool. Put a rule for all tools in this file.
- Keep the versions of submodules and packages, unless the user asks for an update.
- Keep the changes of other people in the working tree. Before you reset, restore,
  rebase, or amend them, get approval from the user.
- Before you install software or change the system, get approval from the user.
- Before you use a credential or change data on a network, get approval from the user.

## Complete the work

- Run the tests in `tests/`. Also run the syntax command of the program, if it has one.
  If you cannot test a change, tell the user.
- Make a small commit for each change that passes the tests.
- If the meaning of a term changes, update [CONTEXT.md](./CONTEXT.md).
