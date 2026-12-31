use v5.36;
use Ref::Util qw(
    is_plain_arrayref
    is_plain_hashref
    is_plain_scalarref
    is_ref
);

my $x = {};
say 'array'  if is_plain_arrayref($x);     # expect: U003
say 'scalar' if is_plain_scalarref($x);    # expect: U003
say 'hash'   if is_plain_hashref($x) && is_ref($x);
