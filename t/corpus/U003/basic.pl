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

if ( $y ) { } elsif ( ref $x ) { }    # expect: U003
until ( $y || ref $x ) { last }    # expect: U003
say 'or'  if $y or ref $x;    # expect: U003
say 'not' if not ref $x eq 'HASH';    # expect: U003
if ( ref($x) ) { }    # expect: U003

sub types ($v) {
    my $ok = ref $v eq 'HASH';    # expect: U003
    $ok ||= ref $v ? 1 : 0;    # expect: U003
    my %h = ( hash => ref $v eq 'HASH', code => 'CODE' ne ref $v );    # expect: U003 U003
    croak( $ok, ref $v eq 'ARRAY' ) if $ok ? ref $v eq 'HASH' : 0;    # expect: U003 U003
    my $n = $ok && ref $v ? 1 : 0;    # expect: U003
    return ref $v eq 'HASH';    # expect: U003
}

sub kind ($v) { return ref $v ? 1 : 0 }    # expect: U003
sub nested    { return ref $_[0]->foo( ref $_[1] eq 'HASH' ) eq 'ARRAY' }    # expect: U003 U003

sub wide ($v) {
    my ( $s, $t, $ok ) = ( q{}, 0, 0 );
    $s .= ref $v eq 'HASH';                  # expect: U003
    $t ||= ref $v eq 'ARRAY';                # expect: U003
    $s .= 'HASH' ne ref $v for 1, 2;         # expect: U003
    $ok = ref $v eq 'HASH' if $t;            # expect: U003
    $ok = 'ARRAY' eq ref $v if $t;           # expect: U003
    $ok = ref $v eq 'HASH' while $t--;       # expect: U003
    $ok = ref $v eq 'HASH' until $t++;       # expect: U003
    $s .= ref $v eq 'HASH' foreach 1, 2;     # expect: U003
    my $rev = 'HASH' eq ref $v;              # expect: U003
    my @l   = ( $t, ref $v ? 1 : 0 );        # expect: U003
    $t = $y // ref $v ? 1 : 0;               # expect: U003
    say 1 if (ref $v);                       # expect: U003
    return ref $v eq 'HASH' if $t;           # expect: U003
    return ref $v eq 'ARRAY' unless $ok;     # expect: U003
    return $t ? 0 : ref $v eq 'HASH';        # expect: U003
}

sub low_or ($v) { return ref $v eq 'HASH' or croak 'no' }    # expect: U003
