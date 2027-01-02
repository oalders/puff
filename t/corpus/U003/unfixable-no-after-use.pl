use v5.36;
use Ref::Util qw(is_ref);
no Ref::Util;

my $x = {};
say 'hash' if ref $x eq 'HASH';    # expect: U003
