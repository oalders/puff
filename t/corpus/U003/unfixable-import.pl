use v5.36;

package Quoted;

use Ref::Util 'is_ref';

my $x = {};
say 'hash' if ref $x eq 'HASH';    # expect: U003

package Empty;

use Ref::Util ();

say 'ref' if ref $x;    # expect: U003
