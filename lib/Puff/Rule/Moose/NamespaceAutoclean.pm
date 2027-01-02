package Puff::Rule::Moose::NamespaceAutoclean;

use v5.36;
use parent 'Puff::Rule';

use Puff::Moose
    qw( class_include framework package_includes package_name package_region package_statements same_package );
use Puff::PPIUtil qw( insert_point line_end );

sub code       {'M005'}
sub summary    {'Moose sugar left in the namespace'}
sub applies_to {'PPI::Statement::Include'}
sub fix_safety {'unsafe'}

my %CLEANER   = map { $_ => 1 } qw( namespace::autoclean namespace::clean namespace::sweep );
my %FRAMEWORK = map { $_ => 1 } qw( Moose Moose::Role Mouse Mouse::Role Moo Moo::Role );

sub explanation {
    return <<~'END';
        `use Moose` imports `has`, `extends`, `with`, `before`, `after`,
        `around` and friends into the class. They stay there after the
        class is built, so they can be called as methods (`$obj->has`), and
        a method of the same name in a subclass or role clashes with them.
        Remove them once the class is compiled:

            use Moose;
            use namespace::autoclean;

        The rule reports `use Moose`, `use Moose::Role`, `use Mouse`,
        `use Mouse::Role`, `use Moo` or `use Moo::Role` in a package that
        has no `use namespace::autoclean`, `use namespace::clean` or
        `use namespace::sweep`, and no `no Moose` (or `no Mouse`, `no Moo`,
        or a `::Role` one) at the top level of the package. One inside a
        `BEGIN` block does not count: it acts by the end of that block. A
        `use Moose` directly inside a `BEGIN` block is reported too. Packages
        are checked one at a time, so in a file with several classes each
        needs its own. `use Moose ()`, which imports nothing, is not
        reported, and a package with more than one such `use` is reported
        once.

        The unsafe fix adds `use namespace::autoclean;` on a new line after
        the `use Moose;` (after its comment, if one ends the line), with the
        indentation of the line the `use` starts on; any other code after
        the `use` on that line moves down with it. It is not offered when
        the `use` has no semicolon, a heredoc starts on its line before it,
        the package says `no namespace::autoclean` (even inside a `BEGIN`
        block), or the `use` is inside a `BEGIN` block, where
        namespace::autoclean would clean the sugar away when the block ends,
        before the class body compiles. It is unsafe because
        namespace::autoclean also removes every other imported function from
        the package, such as `blessed` or `try`, which breaks code that calls
        one as a method or by its full name (`__PACKAGE__->blessed`,
        `My::Class::blessed`), and because the module must be installed.
        namespace::autoclean works with Moo too; namespace::clean, which many
        Moo users choose, is accepted as well.

        `use MooseX::MarkAsMethods autoclean => 1` runs namespace::autoclean
        too, so it counts as a cleaner. An in-house module that cleans the
        namespace for its users is not recognized, and those packages are
        reported; suppress the rule for them.

        namespace::autoclean keeps the subs that `use overload` installs,
        so overloading still works with it.

        This rule is not selected by default. Turn it on with `--select M` or
        `extend-select = ["M"]`.
        END
}

sub check ( $self, $elem, $doc ) {
    my $framework = framework($elem) or return;
    my $region    = package_region($elem);
    my $first     = class_include($region);
    return unless $first && same_package( $first, $elem );
    return if _cleaned($region);
    my $name = package_name($region);
    return $self->violation(
        $elem,
        message => "Package $name uses $framework->{module} without namespace::autoclean or no $framework->{module}",
        fixable => insert_point($elem) && !_no_autoclean($region) && !_in_begin($elem),
    );
}

sub fix ( $self, $violation, $fix ) {
    my $include = $violation->element;
    my $src     = $fix->source;
    my ( $at, $indent ) = line_end( $include, $src ) or return 0;
    $fix->replace_range( $at, $at, "\n${indent}use namespace::autoclean;" );
    return 1;
}

# Top level only: a cleaner or `no` in a BEGIN block acts by the end of that block.
sub _cleaned ($region) {
    for my $statement ( package_statements($region) ) {
        next unless $statement->isa('PPI::Statement::Include');
        my $type   = $statement->type   // next;
        my $module = $statement->module // next;
        return 1 if $type eq 'use' && $CLEANER{$module};
        return 1 if $type eq 'use' && $module eq 'MooseX::MarkAsMethods' && _autoclean_option($statement);
        return 1 if $type eq 'no'  && $FRAMEWORK{$module};
    }
    return 0;
}

# Autoclean inserted into BEGIN { use Moose } would clean when the BEGIN block
# ends, before the class body compiles.
sub _in_begin ($include) {
    my $owner = $include->parent->parent;
    return $owner && $owner->isa('PPI::Statement::Scheduled');
}

# Unlike _cleaned, BEGIN counts: `no namespace::autoclean` there still opts out.
sub _no_autoclean ($region) {
    for my $statement ( package_includes($region) ) {
        return 1 if ( $statement->type // q{} ) eq 'no' && ( $statement->module // q{} ) eq 'namespace::autoclean';
    }
    return 0;
}

# Whether `use MooseX::MarkAsMethods` passes a literal true `autoclean`.
# Only keys count: the elements at even positions of the argument list. The
# value must end the list or be followed by a comma, not by `=>`.
sub _autoclean_option ($include) {
    my @args = $include->arguments;
    @args = map { $_->schildren } map { $_->schildren } @args
        if @args == 1 && $args[0]->isa('PPI::Structure::List');
    my @items = ( [] );
    my @ends;    # the separator after each item
    for my $arg (@args) {
        if ( $arg->isa('PPI::Token::Operator') && $arg->content =~ /\A(?:,|=>)\z/ ) {
            push @ends, $arg->content;
            push @items, [];
        }
        else { push @{ $items[-1] }, $arg }
    }
    pop @items unless @{ $items[-1] };
    for ( my $i = 0 ; $i < @items ; $i += 2 ) {
        my ( $key, $value ) = @items[ $i, $i + 1 ];
        next unless @$key == 1 && ( _literal( $key->[0] ) // q{} ) eq 'autoclean';
        return 0 unless $value && @$value == 1 && !$value->[0]->isa('PPI::Token::Word');
        return 0 if ( $ends[ $i + 1 ] // q{,} ) ne q{,};
        return _literal( $value->[0] ) ? 1 : 0;
    }
    return 0;
}

# The value of a word, number or plain string token, or undef.
sub _literal ($token) {
    return $token->content if $token->isa('PPI::Token::Word');
    return $token->can('literal') ? $token->literal : $token->content if $token->isa('PPI::Token::Number');
    return $token->string
        if $token->isa('PPI::Token::Quote::Single')
        || $token->isa('PPI::Token::Quote::Literal')
        || ( $token->isa('PPI::Token::Quote::Double') && $token->string !~ /[\$\@\\]/ );
    return;
}

1;

# ABSTRACT: M005 - Moose sugar left in the namespace

__END__

=pod

=head1 DESCRIPTION

Reports C<use Moose> (or Moose::Role, Mouse, Mouse::Role, Moo, Moo::Role) in
a package with no C<use namespace::autoclean>, C<use namespace::clean> or
C<use namespace::sweep>, no C<use MooseX::MarkAsMethods> with a true
C<autoclean> option, and no C<no Moose> (or the matching C<no>), at the top
level of the package; one inside a C<BEGIN> block acts by the end of that
block, so it does not count. The imported sugar (C<has>, C<extends>,
C<with>, ...) otherwise stays callable as methods of the class.

The unsafe fix adds C<use namespace::autoclean;> on a new line after the
C<use> (after its comment, if one ends the line), with the indentation of the
line the C<use> starts on, unless the C<use> has no semicolon, a heredoc
starts on its line before it, the C<use> is inside a C<BEGIN> block (where
namespace::autoclean would remove the sugar before the class body compiles),
or the package says C<no namespace::autoclean>. It is unsafe because
namespace::autoclean removes every imported function, not only the Moose
sugar.

Not selected by default; select it with C<M> or C<M005>.

=cut
