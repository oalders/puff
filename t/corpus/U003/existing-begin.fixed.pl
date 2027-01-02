use v5.36;

BEGIN { use Ref::Util qw(is_plain_hashref is_ref) }

my $x = {};
say 'hash' if is_plain_hashref($x);    # expect: U003
say 'ref'  if is_ref($x);
