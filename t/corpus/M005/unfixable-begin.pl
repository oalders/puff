package My::Point;

BEGIN {
    use Moose; # expect: M005
}

has x => ( is => 'ro' );

1;
