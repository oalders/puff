use v5.36;
use Scalar::Util qw( blessed reftype );

my ( $x, $y, $other, %dispatch ) = ( [], 'a', 'HASH' );

my $type = ref $x;
say 'class'   if ref $x eq 'My::Class';
say 'regexp'  if ref $x eq 'Regexp';
say 'other'   if ref $x eq 'LVALUE' || ref $x eq 'IO' || ref $x eq 'VSTRING';
say 'lower'   if ref $x eq 'hash';
say 'var'     if ref $x eq $other;
say 'heredoc' if ref $x eq <<'END';
HASH
END
$dispatch{ ref $x } = 1;
$dispatch{ref} = 1;
say ref $x;
say lc ref $x;
say 'shift'  if ref shift @ARGV;
say 'deref'  if ref $$x;
say 'refgen' if ref \$x;
say 'util'   if reftype $x eq 'HASH' || blessed $x;
say 'method' if $y->ref;
say 'core'   if CORE::ref $x;
say $y . ref $x ? 1 : 0;
say 'cat'    if ref $x . 'y';
say 'match'  if ref $x =~ /H/;
say 'sum'    if ref $x + 1;
say 'bang'   if !ref $x eq 'HASH';
say 'concat' if ref $x eq 'HA' . 'SH';
say 'left'   if $y . ref $x eq 'HASH';
my $value = $y && ref $x;
if ( my $t = ref $x ) { }
say 'assign' if $y = ref $x;
say 'paren-or'  if ( ref $x || "" ) eq "HASH";
say 'paren'     if ( ref $x ) eq "HASH";
say 'paren-cat' unless ( ref $x ) . "a";
say 'lc'        if lc ref $x eq 'HASH';
my $default = ref $x || 'none';
my @pair    = ( ref $x, 1 );
sub kind { return ref $x }
sub foo { }
foo ref $x eq 'HASH';
print ref $x ? 'y' : 'n';
my $r = defined ref $x ? 1 : 0;
$r = ref $x eq 'HASH' x 2;
$y = $other . ref $x eq 'HASH';
say 1 if (ref $x) and $y;
say 1 if (ref $x) ? 1 : 0;
$y ? ref $x : 0;
my $t;
$t = ref $x if $y;
sub modifier { return ref $x unless $y }
my @s;
push @s, ref $x for 1, 2;
my @l;
say 1, ref $x for @l;
