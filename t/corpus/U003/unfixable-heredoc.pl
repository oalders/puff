package Alone;
use strict;
use constant HELP => <<EOT;
help
EOT
sub alone { ref $_[0] eq q{HASH} }    # expect: U003

package Shared;
use constant USAGE => <<EOT; use warnings;
usage
EOT
sub shared { ref $_[0] eq q{HASH} }    # expect: U003

1;
