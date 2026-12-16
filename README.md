# pkg-goto

A plugin for [Fisherman](https://github.com/jorgebucaran/fisher) version 4.

Requires a working `ruby` command on the system.

## Install

    fisher install carlosjhr64/pkg-goto

## Features

* Quickly change directory by `basename`.
* Runs `fish_greeting` on successfully going to the directory.

## Usage

    ~> goto [<basename>+]

The shortest length path of the filtered list is picked.
If any of the `basename`s starts with a dot, hidden directories will be included.
If the first given `basename` can be interpreted as
an environment variable set to an existing path,
it'll search through that path.

# License

[MIT](http://opensource.org/licenses/MIT) © CarlosJHR64
