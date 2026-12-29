package Ref::Util;

# Stand-in for t/fixed-compiles.t, so the U003 fixtures compile without the
# real (optional) module installed.

use v5.36;

use Exporter qw( import );

our @EXPORT_OK = qw(
    is_ref is_plain_arrayref is_plain_hashref is_plain_coderef is_plain_scalarref
    is_plain_globref is_plain_refref is_plain_formatref
);
our %EXPORT_TAGS = ( all => \@EXPORT_OK );

sub is_ref             ($x) { !!ref $x }
sub is_plain_arrayref  ($x) { ref $x eq 'ARRAY' }
sub is_plain_hashref   ($x) { ref $x eq 'HASH' }
sub is_plain_coderef   ($x) { ref $x eq 'CODE' }
sub is_plain_scalarref ($x) { ref $x eq 'SCALAR' }
sub is_plain_globref   ($x) { ref $x eq 'GLOB' }
sub is_plain_refref    ($x) { ref $x eq 'REF' }
sub is_plain_formatref ($x) { ref $x eq 'FORMAT' }

1;
