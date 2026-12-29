use v5.36;
use Carp qw( croak );

my ( $x, $y, @list ) = ( [], {} );

if ( ref $x eq 'ARRAY' || ref $x ne 'ARRAY' || 'ARRAY' eq ref $x || 'ARRAY' ne ref $x ) { }    # expect: U003 U003 U003 U003
if ( ref($x) eq "HASH" || ref($x) ne "HASH" || "HASH" eq ref($x) || "HASH" ne ref($x) ) { }    # expect: U003 U003 U003 U003
if ( ref( $x ) eq q{CODE} || ref $x ne q{CODE} || q{CODE} eq ref $x || q{CODE} ne ref $x ) { }  # expect: U003 U003 U003 U003
if ( ref $x eq 'SCALAR' || ref $x ne 'SCALAR' || 'SCALAR' eq ref $x || 'SCALAR' ne ref $x ) { }    # expect: U003 U003 U003 U003
if ( ref $x eq 'GLOB' || ref $x ne 'GLOB' || 'GLOB' eq ref $x || 'GLOB' ne ref $x ) { }    # expect: U003 U003 U003 U003
if ( ref $x eq 'REF' || ref $x ne 'REF' || 'REF' eq ref $x || 'REF' ne ref $x ) { }    # expect: U003 U003 U003 U003
if ( ref $x eq 'FORMAT' || ref $x ne 'FORMAT' || 'FORMAT' eq ref $x || 'FORMAT' ne ref $x ) { }    # expect: U003 U003 U003 U003

unless ( ref $x->{a}[0]->list(1) ) { }    # expect: U003
while ( ref $y && $y->{next} ) { $y = $y->{next} }    # expect: U003
for (@list) {
    next unless ref;           # expect: U003
    croak 'hash' if ref() eq 'HASH';    # expect: U003
    croak 'not' if not ref;    # expect: U003
}

sub check_cb ($cb) {
    return unless ref $cb;    # expect: U003
    return $cb && ref $cb ? 1 : 0;    # expect: U003
}

sub first_cb {
    croak 'no' if !ref $_[0];    # expect: U003
    return;
}
