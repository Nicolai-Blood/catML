# Assignment 8, CS3250

This repository contains a (template) implementation of CatML, an ML variant used at UVM for CS3250.

## Building this repository with `dune`

This repository can be built with [`dune`](https://github.com/ocaml/dune), a build system for OCaml projects. It helps manage linking when your project is made up of multiple `.ml` files.

### Install `dune`

Check if dune is already installed via the following terminal command:

```
$ dune --version
```

If the command is not found, you can install it via `opam` [(detailed instructions)](https://dune.readthedocs.io/en/latest/howto/install-dune.html).

```
$ opam install dune
$ eval $(opam config env)
$ dune --version
```

### Build the project

With `dune` installed, you can build the project by running `dune build` from the command line.

```
$ dune build
```

You can also access the project modules by running `dune utop`, which will build the project and then open the `utop` toplevel. Different files (such as `src/lang.ml`) correspond to OCaml modules, and data structures (such as the `Var` constructor in the CatML AST) can be accessed via `CatML.Lang.Bool`, where `CatML` is the overall name of the project.

### Structure of the repository

```
- <root>
  - dune-project
  - src
    - dune
    - lang.ml
    - lexer.mll
    - parser.mly
    - main.ml
  - examples
    - fact.catml
    - basic.catml
```

The `dune-project` plaintext file at the top level tells dune how to build your project. The file `src/dune` tells dune the name of the library (`CatML`) and the fact that we have a ocamllex file `lexer.mll` and a menhir parser specification file `parser.mly` in the `src` subdirectory.

```
(library (name CatML))
(menhir (modules parser))
(ocamllex lexer)
```

The files in the `src` directory include:

- `lang.ml`: The main definition of the CatML language, including syntax, evaluation, and type checking
- `lexer.mll`: The specification of the lexer used by ocamllex
- `parser.mly`: The specification of the parser used by menhir
- `main.ml`: Demonstration of how to access the lexer and parser generated from the above files

In the `examples` directory I have included two sample CatML programs. You should write your own additional CatML programs to test your work.

## Other Resources

1. Parsing and lexing generators in OCaml, [OCaml Programming, Correct + Efficient + Beautiful](https://cs3110.github.io/textbook/chapters/interp/parsing.html)
2. Parsing with OCamllex and Menhir, [Real World OCaml](https://dev.realworldocaml.org/parsing-with-ocamllex-and-menhir.html)
3. [Dune build system reference](https://github.com/ocaml/dune)

## How to interact with a CatML program

There are two ways to interact with my catML program. First is just to compile it with dune (`dune build`), then run a .catML file with 
```
./_build/default/src/main.exe dir/filename.catML
``` 
alternatively you can run it with ```dune exec catml examples/fact.catML``` to rebuild the project first. Alternatively you can install it in your current opam switch using `dune install` and then run it from anywhere using 
```
catml dir/filename.catML
``` 
as long as you are using the same switch. You may need to run 
```
$ eval $(opam config env)
``` 
first after `dune install`. You cannot run it from UTOP since run_cat_file() expects a command line argument to be passed to it. So if you were to call it from 


# Reflection Questions

1. If you worked as a group, list all the group members.

I worked alone.

2. Did you use generative AI to assist you in implementing this project? If so, briefly explain how you used it and for which components.

Yes, mostly for getting the dune and opam stuff working. I do not think it was strictly needed but I did initially have a good bit of trouble when installing OPAM at the beginning of the semester. There were many multiple
switches of different versions so I cleaned all that up and just being able to ask general questions about DUNE and OPAM behavior to AI was helpful. 
I also used it to help me rewrite some of my Dune files. I used the default Dune init command to start my project rather than cloning the starter repo (that was the wrong choice because I ended up copying over most of the starter repo anyway) so there were parts of the project structure that were either missing or not needed. 
As well I used AI to help me understand exactly how the Lexer and Parser interact with each other in code. The videos by Micheal Ryan Clarkson linked to on the parsing section of the textbook were equally helpful. It also made me aware of the fact that I could install the catml package into my OPAM switch as noted in the how to interact section.
Of course this is how it works generally when installing dune, lsp, etc to a switch but I wasnt aware of `dune install` being the way to install your own package into the switch. 
I also used it to help understand how the Parser/Lexer (mostly parser) handled errors. For example the Parser.Error included in the `parser.mli` file that is then used in the match statement in for run_cat_file() in `main.ml`.
The AI never touched any files "itself" on my machine though.


3. Did you make any design decisions that we should know about?

I am not sure this counts as a design decision but there are type annotations for both Fun and Fix. Although it is not on the catMLF pdf it was the way we had discussed typing them in class.
For `+`, `*`, `=`, `And`, `Or` the left side always steps first until it cannot be reduced anymore and then the right side is attemped to be evaluated although in the catMLF either the left or right expression can be reduced first. The run_cat_file() uses multistep so it does not print out each step in the evaluation.


4. Did you implement any of the extra credit features? Briefly summarize your work.

No, none of the extra credit features were implemented.

5. Any feedback on the structure of this assignment?

None that comes to mind. I really struggled with this one but I think that comes down entirely to me and not the assignment structure. I definately feel I have a better understanding of catML from doing it though. As I mentioned above I thought the videos from Micheal Ryan Clarkson were great including those not included on the linked-to page.
