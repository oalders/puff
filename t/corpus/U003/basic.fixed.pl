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
