package My::Point;

use Moose; # expect: M005
no namespace::autoclean;

has x => ( is => 'ro' );

package My::Line;

use Moose; # expect: M005
BEGIN { no namespace::autoclean }

has y => ( is => 'ro' );

1;
