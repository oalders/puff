use v5.36; use strict;

my $x = {};
if ( ref $x    # expect: U003
    eq 'HASH' ) { }
say 'ref' if ref $x;    # expect: U003

package Other;

use Ref::Util 'is_ref';

say 'hash' if ref $x eq 'HASH';    # expect: U003
