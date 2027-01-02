use strict; use warnings;
use Ref::Util qw(is_ref);
my $x = {};
print "ref\n" if is_ref($x);    # expect: U003
