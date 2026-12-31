# NAME

Puff - A Perl linter and fixer, inspired by ruff

# VERSION

version 0.000001

# SYNOPSIS

    cpanm Puff

    puff check lib/                         # lint a directory
    puff check --diff --unsafe-fixes        # show every fix as a diff
    puff check --fix                        # apply the safe fixes
    puff rules                              # list every rule
    puff rule S002                          # explain one rule

    # A minimal .puff.toml in the project root:
    extend-select = ["Q"]    # add the quote style rules
    ignore        = ["S011"]

# DESCRIPTION

puff is a linter and fixer for Perl, inspired by Python's ruff. Each rule
has a short stable code (such as `S002`), can carry an automatic fix, and
says how safe that fix is. Adding a rule takes one small module and a few
fixture files. It parses files with [PPI](https://metacpan.org/pod/PPI) and never runs the code it
checks. A `.puff.toml` that sets `rule-paths` does make puff load and
run the rule modules it names; see ["rule-paths runs code" in puff](https://metacpan.org/pod/puff#rule-paths-runs-code), and use
`--no-config` on code you do not trust.

By default puff runs the security (`S`) and likely-bug (`B`) rules, except
`S018`, `S019`, `S020`, `B007`, `B008`, `B009` and `B010`, which you
select by code; the other rules are opt-in. puff does not format code; use
[perltidy](https://metacpan.org/pod/perltidy) for that.

# INSTALL

puff needs Perl 5.36 or newer.

    cpanm Puff

From a checkout of the repository:

    cpanm --installdeps .
    perl -Ilib bin/puff check

# USAGE

    $ puff check
    lib/Demo.pm:5:5: S002 Use three-argument open [**]
    lib/Demo.pm:5:5: S003 Bareword filehandle FH; use a lexical filehandle [**]
    Found 2 violations (checked 1 file).
    2 more fixable with --unsafe-fixes

Each line is `file:line:column: CODE message`. `[*]` means `--fix` will
fix it; `[**]` means it has an unsafe fix, which also needs
`--unsafe-fixes`; no marker means no fix is offered. See [puff](https://metacpan.org/pod/puff) for every
option, the exit codes, JSON output and the config file.

# FIX SAFETY

Every fix is either safe or unsafe. A safe fix does not change what the
program does; an unsafe fix can, so review it.

- `puff check --fix` applies safe fixes only.
- `puff check --fix --unsafe-fixes` (or `unsafe-fixes = true` in
the config) applies both.
- `puff check --diff` prints the fixes as a unified diff and writes
nothing; add `--unsafe-fixes` to include the unsafe ones.

The default security rules all have unsafe fixes or none, so plain `--fix`
changes nothing for them. Look at `--diff --unsafe-fixes` first.

# RULES

    Code  Name                   Fix     Summary
    S001  InsecureRand           unsafe  rand/srand is not cryptographically secure
    S002  TwoArgOpen             unsafe  Use three-argument open
    S003  BarewordFilehandle     unsafe  Use a lexical filehandle instead of a bareword
    S004  StringEval             none    Do not eval a string built at runtime
    S005  TLSVerifyDisabled      unsafe  Do not turn off TLS certificate or SSH host key verification
    S006  WeakHash               none    Do not use MD5, SHA-1 or crypt for security
    S007  InsecureTempFile       none    Do not build a temporary file name yourself
    S008  ShellCommand           unsafe  Do not pass a command built at runtime to the shell
    S009  WorldWritable          none    Do not make files world-writable
    S010  PredictableToken       none    Do not hash the time, PID or rand to make a token
    S011  TimingCompare          none    Compare secrets in constant time
    S012  UnsafeDeserialize      unsafe  Do not deserialize untrusted data with Storable or code-loading YAML
    S013  SQLInjection           none    Variable interpolated or concatenated into SQL
    S014  ExtensionRegex         unsafe  Anchor a file extension check with \z
    S015  PathPrefix             unsafe  Directory containment checked with a bare prefix test
    S016  RequireRuntimePath     none    Do not require or do a file name computed at runtime
    S017  HTMLEscapeQuote        unsafe  Escape ' in a hand-written HTML escaper
    S018  ShellString            none    Constant command string runs /bin/sh
    S019  RegexInterpolation     unsafe  Variable interpolated into a regex without \Q
    S020  HTTPTimeout            none    HTTP client created without a timeout
    Q001  SimpleStringQuotes     safe    Use single quotes for a string with nothing to interpolate
    Q002  HashKeyQuotes          safe    Hash key does not need quotes
    Q003  EmptyQuotes            safe    Use q{} for an empty string
    Q004  AmpersandCall          unsafe  Call a sub without the & sigil
    B001  UselessRegexModifiers  unsafe  Modifiers on a match against a lone qr// object are ignored
    B002  AggregateAssignRef     unsafe  Array or hash assigned a [...] or {...} reference
    B003  LeadingZeros           safe    Number with a leading zero is octal
    B004  IndirectObject         unsafe  Indirect object syntax
    B005  TryTinySemicolon       unsafe  Try::Tiny try/catch is not ended with a semicolon
    B006  UnusedVariable         unsafe  Lexical variable is declared but never used
    B007  RedeclaredVariable     none    Lexical variable is redeclared in the same scope
    B008  ShadowedVariable       none    Lexical variable shadows one from an enclosing scope
    B009  FormatArgCount         none    sprintf/printf argument count does not match the format
    B010  DecimalMode            unsafe  File mode given as a decimal literal
    M001  RequireMakeImmutable   unsafe  Moose class never calls make_immutable
    M002  HasWithoutIs           none    Attribute declared with has but no is
    M003  LazyWithoutBuilder     none    Lazy attribute has no default or builder
    M004  RedundantSuperBuild    unsafe  BUILD or DEMOLISH calls the parent one, which already runs
    M005  NamespaceAutoclean     unsafe  Moose sugar left in the namespace
    U001  UseParent              unsafe  use base instead of use parent
    U002  PrintToSay             safe    print with a trailing newline can be say
    U003  RefUtil                unsafe  ref type check has a Ref::Util function
    A001  DollarAB               none    Do not use $a or $b outside sort and pair functions
    T001  OkCompare              unsafe  Use is/isnt instead of ok with eq, ==, ne or !=
    R001  UnlessElse             safe    Use if/else instead of unless/else
    R002  VoidMap                none    map or grep in void context
    P001  (built in)             none    suppression comment must list codes

`T001`'s fix is safe for `eq` with [Test::More](https://metacpan.org/pod/Test%3A%3AMore), and unsafe otherwise.
`puff rule CODE` prints a rule's full explanation: what it reports, what
its fix does, when the fix is declined, its options and its CWE numbers.

Rule codes follow ruff's prefixes where ruff has an equivalent:

    Prefix  Meaning                                    Ruff equivalent
    S       Security; selected by default              S (flake8-bandit)
    Q       Quotes                                     Q (flake8-quotes)
    B       Likely bugs; selected by default           B (flake8-bugbear)
    M       Moose, Mouse and Moo classes               none
    U       Upgrades to newer idioms                   UP (pyupgrade)
    A       Misused builtin variables                  A (flake8-builtins)
    T       Test style                                 PT (flake8-pytest-style)
    R       Readability: simpler equivalent code       SIM (flake8-simplify)
    P       puff's own checks; always on               none

# SEE ALSO

- [puff](https://metacpan.org/pod/puff): the command-line reference (options, output formats, exit
codes, config file and suppressions).
- [Puff::Rule](https://metacpan.org/pod/Puff%3A%3ARule): writing a rule of your own.
- [Puff::Test](https://metacpan.org/pod/Puff%3A%3ATest): testing a rule with a corpus of fixture files.

# AUTHOR

Olaf Alders <olaf@wundersolutions.com>

# COPYRIGHT AND LICENSE

This software is copyright (c) 2026 by Olaf Alders.

This is free software; you can redistribute it and/or modify it under
the same terms as the Perl 5 programming language system itself.
