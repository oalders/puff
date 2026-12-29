use v5.36;
use Ref::Util qw( is_ref is_plain_arrayref );

my $x = {};
say 'hash' if ref $x eq 'HASH';         # expect: U003
say 'ref'  if ref $x;                   # expect: U003
say 'list' if is_plain_arrayref($x);
