package Puff;

use v5.36;

our $VERSION = '0.000001';

1;

# ABSTRACT: A Perl linter and fixer, inspired by ruff

__END__

=pod

=begin :prelude

=for test_synopsis BEGIN { die "SKIP: shell commands, not Perl\n" }

=end :prelude

=head1 SYNOPSIS

    cpanm Puff

    puff check lib/                         # lint a directory
    puff check --diff --unsafe-fixes        # show every fix as a diff
    puff check --fix                        # apply the safe fixes
    puff rules                              # list every rule
    puff rule S002                          # explain one rule

    # A minimal .puff.toml in the project root:
    extend-select = ["Q"]    # add the quote style rules
    ignore        = ["S011"]

=head1 DESCRIPTION

puff is a linter and fixer for Perl, inspired by Python's ruff. Each rule
has a short stable code (such as C<S002>), can carry an automatic fix, and
says how safe that fix is. Adding a rule takes one small module and a few
fixture files. It parses files with L<PPI> and never runs the code it
checks. A F<.puff.toml> that sets C<rule-paths> does make puff load and
run the rule modules it names; see L<puff/"rule-paths runs code">, and use
C<--no-config> on code you do not trust.

By default puff runs the security (C<S>) and likely-bug (C<B>) rules, except
C<S018>, C<S019>, C<S020>, C<B007>, C<B008>, C<B009> and C<B010>, which you
select by code; the other rules are opt-in. puff does not format code; use
L<perltidy> for that.

=head1 INSTALL

puff needs Perl 5.36 or newer.

    cpanm Puff

From a checkout of the repository:

    cpanm --installdeps .
    perl -Ilib bin/puff check

=head1 USAGE

    $ puff check
    lib/Demo.pm:5:5: S002 Use three-argument open [**]
    lib/Demo.pm:5:5: S003 Bareword filehandle FH; use a lexical filehandle [**]
    Found 2 violations (checked 1 file).
    2 more fixable with --unsafe-fixes

Each line is C<file:line:column: CODE message>. C<[*]> means C<--fix> will
fix it; C<[**]> means it has an unsafe fix, which also needs
C<--unsafe-fixes>; no marker means no fix is offered. See L<puff> for every
option, the exit codes, JSON output and the config file.

=head1 FIX SAFETY

Every fix is either safe or unsafe. A safe fix does not change what the
program does; an unsafe fix can, so review it.

=over

=item * C<puff check --fix> applies safe fixes only.

=item * C<puff check --fix --unsafe-fixes> (or C<unsafe-fixes = true> in
the config) applies both.

=item * C<puff check --diff> prints the fixes as a unified diff and writes
nothing; add C<--unsafe-fixes> to include the unsafe ones.

=back

The default security rules all have unsafe fixes or none, so plain C<--fix>
changes nothing for them. Look at C<--diff --unsafe-fixes> first.

=head1 RULES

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

C<T001>'s fix is safe for C<eq> with L<Test::More>, and unsafe otherwise.
C<puff rule CODE> prints a rule's full explanation: what it reports, what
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

=head1 SEE ALSO

=over

=item * L<puff>: the command-line reference (options, output formats, exit
codes, config file and suppressions).

=item * L<Puff::Rule>: writing a rule of your own.

=item * L<Puff::Test>: testing a rule with a corpus of fixture files.

=back

=cut
