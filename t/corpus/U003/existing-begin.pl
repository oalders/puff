use v5.36;

BEGIN { use Ref::Util qw(is_ref) }

my $x = {};
say 'hash' if ref $x eq 'HASH';    # expect: U003
say 'ref'  if is_ref($x);
