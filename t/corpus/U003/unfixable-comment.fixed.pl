use v5.36;
use Ref::Util qw(is_ref);

my $x = {};
if ( ref $x    # expect: U003
    eq 'HASH' ) { }
say 'ref' if is_ref($x);    # expect: U003
