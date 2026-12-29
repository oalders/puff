use v5.36;
use Ref::Util qw( is_ref is_plain_arrayref is_plain_hashref );

my $x = {};
say 'hash' if is_plain_hashref($x);         # expect: U003
say 'ref'  if is_ref($x);                   # expect: U003
say 'list' if is_plain_arrayref($x);
