# Contributing to puff

`README.md` is generated from the POD in `lib/Puff.pm` by `dzil build`; edit
the POD, not the README. The command reference is the POD in `bin/puff`.

To keep the dependencies inside the checkout, use
`cpanm -L local --installdeps .` and run puff with
`perl -Ilib -Ilocal/lib/perl5 bin/puff`.

Tidying and linting run through [precious](https://github.com/houseabsolute/precious),
configured in `precious.toml`. It runs perltidy (with `.perltidyrc`),
perlcritic (with `.perlcriticrc`), puff itself with its default rules, and
omegasort on `.gitignore`. You need `precious` and `omegasort` on your
`PATH` (both have prebuilt binaries on their GitHub release pages). The Perl
tools are develop prerequisites; Perl::Tidy is pinned to one release so
everyone formats the same way:

    cpanm -L local --installdeps --with-develop .

    precious lint --all     # check every file
    precious tidy --all     # reformat every file in place
    precious lint --staged  # check only what you are about to commit

If you installed the develop prerequisites into `local/` as above, precious
needs `local/bin` on `PATH` (for perltidy and perlcritic) and `local/lib/perl5`
on `PERL5LIB` (for the modules they load). From the repository root:

    export PATH=$PWD/local/bin:$PATH
    export PERL5LIB=$PWD/local/lib/perl5${PERL5LIB:+:$PERL5LIB}
    precious lint --all

Keep any existing `PERL5LIB` at the end, as above, rather than overwriting it:
otherwise modules installed elsewhere (for example in `~/perl5`) become
invisible.

`t/corpus/` is left alone: its fixtures are compared byte for byte by the
tests. Run the test suite from the repository root:

    prove -lr -Ilocal/lib/perl5 t
