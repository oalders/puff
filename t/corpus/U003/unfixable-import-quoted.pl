use v5.36;
use Ref::Util 'is_ref';

my $x = {};
say 'hash' if ref $x eq 'HASH';    # expect: U003
