use v5.36;
use Carp qw( croak );
use Ref::Util qw(is_plain_arrayref is_plain_coderef is_plain_formatref is_plain_globref is_plain_hashref is_plain_refref is_plain_scalarref is_ref);

my ( $x, $y, @list ) = ( [], {} );

if ( is_plain_arrayref($x) || !is_plain_arrayref($x) || is_plain_arrayref($x) || !is_plain_arrayref($x) ) { }    # expect: U003 U003 U003 U003
if ( is_plain_hashref($x) || !is_plain_hashref($x) || is_plain_hashref($x) || !is_plain_hashref($x) ) { }    # expect: U003 U003 U003 U003
if ( is_plain_coderef( $x ) || !is_plain_coderef($x) || is_plain_coderef($x) || !is_plain_coderef($x) ) { }  # expect: U003 U003 U003 U003
if ( is_plain_scalarref($x) || !is_plain_scalarref($x) || is_plain_scalarref($x) || !is_plain_scalarref($x) ) { }    # expect: U003 U003 U003 U003
if ( is_plain_globref($x) || !is_plain_globref($x) || is_plain_globref($x) || !is_plain_globref($x) ) { }    # expect: U003 U003 U003 U003
if ( is_plain_refref($x) || !is_plain_refref($x) || is_plain_refref($x) || !is_plain_refref($x) ) { }    # expect: U003 U003 U003 U003
if ( is_plain_formatref($x) || !is_plain_formatref($x) || is_plain_formatref($x) || !is_plain_formatref($x) ) { }    # expect: U003 U003 U003 U003

unless ( is_ref($x->{a}[0]->list(1)) ) { }    # expect: U003
while ( is_ref($y) && $y->{next} ) { $y = $y->{next} }    # expect: U003
for (@list) {
    next unless is_ref($_);           # expect: U003
    croak 'hash' if is_plain_hashref($_);    # expect: U003
    croak 'not' if not is_ref($_);    # expect: U003
}

sub check_cb ($cb) {
    return unless is_ref($cb);    # expect: U003
    return $cb && is_ref($cb) ? 1 : 0;    # expect: U003
}

sub first_cb {
    croak 'no' if !is_ref($_[0]);    # expect: U003
    return;
}

if ( $y ) { } elsif ( is_ref($x) ) { }    # expect: U003
until ( $y || is_ref($x) ) { last }    # expect: U003
say 'or'  if $y or is_ref($x);    # expect: U003
say 'not' if not is_plain_hashref($x);    # expect: U003
if ( is_ref($x) ) { }    # expect: U003

sub types ($v) {
    my $ok = is_plain_hashref($v);    # expect: U003
    $ok ||= is_ref($v) ? 1 : 0;    # expect: U003
    my %h = ( hash => is_plain_hashref($v), code => !is_plain_coderef($v) );    # expect: U003 U003
    croak( $ok, is_plain_arrayref($v) ) if $ok ? is_plain_hashref($v) : 0;    # expect: U003 U003
    my $n = $ok && is_ref($v) ? 1 : 0;    # expect: U003
    return is_plain_hashref($v);    # expect: U003
}

sub kind ($v) { return is_ref($v) ? 1 : 0 }    # expect: U003
sub nested    { return is_plain_arrayref($_[0]->foo( is_plain_hashref($_[1]) )) }    # expect: U003 U003

sub wide ($v) {
    my ( $s, $t, $ok ) = ( q{}, 0, 0 );
    $s .= is_plain_hashref($v);                  # expect: U003
    $t ||= is_plain_arrayref($v);                # expect: U003
    $s .= !is_plain_hashref($v) for 1, 2;         # expect: U003
    $ok = is_plain_hashref($v) if $t;            # expect: U003
    $ok = is_plain_arrayref($v) if $t;           # expect: U003
    $ok = is_plain_hashref($v) while $t--;       # expect: U003
    $ok = is_plain_hashref($v) until $t++;       # expect: U003
    $s .= is_plain_hashref($v) foreach 1, 2;     # expect: U003
    my $rev = is_plain_hashref($v);              # expect: U003
    my @l   = ( $t, is_ref($v) ? 1 : 0 );        # expect: U003
    $t = $y // is_ref($v) ? 1 : 0;               # expect: U003
    say 1 if (is_ref($v));                       # expect: U003
    return is_plain_hashref($v) if $t;           # expect: U003
    return is_plain_arrayref($v) unless $ok;     # expect: U003
    return $t ? 0 : is_plain_hashref($v);        # expect: U003
}

sub low_or ($v) { return is_plain_hashref($v) or croak 'no' }    # expect: U003
