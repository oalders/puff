use v5.36;
use Ref::Util ();

my $x = {};
say 'ref' if ref $x;    # expect: U003
