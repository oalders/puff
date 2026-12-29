use v5.36;
use Ref::Util qw(
    is_plain_hashref
    is_ref
);

my $x = {};
say 'array'  if ref $x eq 'ARRAY';     # expect: U003
say 'scalar' if ref $x eq 'SCALAR';    # expect: U003
say 'hash'   if is_plain_hashref($x) && is_ref($x);
