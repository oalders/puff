package Puff::Rule::Upgrade::RefUtil;

use v5.36;
use parent 'Puff::Rule';

use Puff::Moose   qw( package_block package_includes package_region package_statements );
use Puff::PPIUtil qw( insert_point is_builtin_call is_constant_string line_end );
use Scalar::Util  qw( refaddr weaken );

sub code       {'U003'}
sub summary    {'ref type check has a Ref::Util function'}
sub applies_to {'PPI::Token::Word'}
sub fix_safety {'unsafe'}

sub explanation {
    return <<~'END';
        Ref::Util checks what kind of reference a value is with one call,
        which is faster than comparing the string `ref` returns and cannot
        be broken by a typo in the type name:

            if ( is_plain_hashref($x) ) { ... }    # ref $x eq 'HASH'
            return unless is_ref($cb);              # return unless ref $cb

        The rule reports `ref ARG eq 'TYPE'` and `ref ARG ne 'TYPE'` (in
        either operand order, with any quotes) for ARRAY, HASH, CODE,
        SCALAR, GLOB, REF and FORMAT, which map to is_plain_arrayref,
        is_plain_hashref, is_plain_coderef, is_plain_scalarref,
        is_plain_globref, is_plain_refref and is_plain_formatref; `ne`
        maps to the negated call. The is_plain_* form is the match because
        `ref` returns the class name for a blessed reference, so
        `ref $x eq 'HASH'` is false for an object. The comparison is
        reported where nothing next to it binds tighter than `eq`: as a
        condition, an operand of a logical operator or `?:`, an assigned or
        returned value, or a list item. A bare `ref ARG` is reported, as
        is_ref, only where its value is used as a boolean: after `!` or
        `not`, before `?`, or as an if, unless, elsif, while or until
        condition, alone or joined to others by logical operators.
        ARG is a scalar variable with any subscripts and method calls, a
        parenthesised argument, or nothing (meaning `$_`). Regexp, LVALUE,
        IO and VSTRING have no exact Ref::Util function and are left alone,
        as are class names and `ref` whose value is used as a string.

        The fix rewrites the check, keeping `not` (`not ref $x` becomes
        `not is_ref($x)`, since `!` binds tighter), and imports the
        functions the package needs: it adds them to the package's
        `use Ref::Util qw(...)`, in order if that list is sorted, or adds
        `use Ref::Util qw(...);` after the package's leading `use`
        statements, or after its `package` statement. A
        `use Ref::Util qw(...)` inside a BEGIN block is extended too. It is
        not offered when a comment is inside the check, when the package
        imports Ref::Util without a `qw(...)` list, when the package says
        `no Ref::Util`, or when there is no line to add the import after.

        The fix is unsafe because it adds Ref::Util, a module not in core
        that the project may not declare as a dependency; because a
        reference blessed into a class literally named HASH, ARRAY and so
        on now fails the check; and because is_plain_scalarref is also true
        for references `ref` reports as LVALUE or VSTRING, such as
        `\substr(...)` and `\v1.2`.

        This rule is not selected by default. Turn it on with `--select U` or
        `extend-select = ["U"]`.
        END
}

my %PLAIN    = map { $_ => 'is_plain_' . lc($_) . 'ref' } qw( ARRAY HASH CODE SCALAR GLOB REF FORMAT );
my %LOGICAL  = map { $_ => 1 } qw( && || // and or xor );
my %POSTFIX  = map { $_ => 1 } qw( if unless while until );
my %MODIFIER = map { $_ => 1 } keys %POSTFIX, qw( for foreach );
my %WIDE     = map { $_ => 1 } ( ',', '=>', '?', ':' );
my $ASSIGN   = qr/\A(?:[^=!<>]*|<<|>>)=\z/;

sub check ( $self, $elem, $doc ) {
    my $match = $self->_doc_facts($doc)->{ refaddr $elem } or return;
    return $self->violation(
        $elem,
        message => "Use $match->{name} from Ref::Util instead of ref",
        fixable => $match->{import} ? 1 : 0,
    );
}

sub fix ( $self, $violation, $fix ) {
    my $word   = $violation->element;
    my $match  = $self->_doc_facts( $word->top )->{ refaddr $word } or return 0;
    my $import = $match->{import}                                   or return 0;
    my $src    = $fix->source;
    $fix->replace_range( $src->start_of( $match->{first} ), $src->end_of( $match->{last} ), $match->{text} );

    # Every fix in the package makes the same import edits, so Puff::Edits applies them once.
    if ( $import->{after} ) {
        my ( $at, $indent ) = line_end( $import->{after}, $src );
        $fix->replace_range( $at, $at, "\n${indent}use Ref::Util qw(@{ $import->{names} });" );
    }
    else {
        _extend( $fix, $import->{words}, @{ $import->{names} } );
    }
    return 1;
}

# The matches are found once per document, because each fix needs every
# name its package imports. The weakened reference goes undef when the
# document is freed, so a re-parsed document never sees stale answers.
sub _doc_facts ( $self, $doc ) {
    unless ( $self->{facts_doc} && $self->{facts_doc} == $doc ) {
        $self->{facts_doc} = $doc;
        weaken( $self->{facts_doc} );
        my ( %match, %names, %region );
        for my $word ( @{ $doc->find('PPI::Token::Word') || [] } ) {
            my $match = _match($word) or next;
            $match{ refaddr $word } = $match;
            next if _has_comment( $match->{first}, $match->{last} );
            my $region = package_region($word);
            $region{ refaddr $region }                  = $region;
            $names{ refaddr $region }{ $match->{name} } = 1;
            $match->{region}                            = refaddr $region;
        }
        my %import = map { $_ => scalar _import( $region{$_}, sort keys %{ $names{$_} } ) } keys %region;
        $_->{import}   = $import{ $_->{region} // q{} } for values %match;
        $self->{facts} = \%match;
    }
    return $self->{facts};
}

sub _match ($word) {
    return unless $word->content eq 'ref' && is_builtin_call($word);
    my ( $arg, $end ) = _argument($word) or return;

    my $op = $end->snext_sibling;
    if ( my $type = _compare( $op, $op && $op->snext_sibling ) ) {
        my $lit = $op->snext_sibling;
        return unless _left_ok( $word->sprevious_sibling, 1 ) && _right_ok( $lit->snext_sibling, 1 );
        return _found( $word, $lit, $type, $arg, $op->content eq 'ne' );
    }
    $op = $word->sprevious_sibling;
    if ( my $type = _compare( $op, $op && $op->sprevious_sibling ) ) {
        my $lit = $op->sprevious_sibling;
        return unless _left_ok( $lit->sprevious_sibling, 1 ) && _right_ok( $end->snext_sibling, 1 );
        return _found( $lit, $end, $type, $arg, $op->content eq 'ne' );
    }

    my ( $prev, $next ) = ( $word->sprevious_sibling, $end->snext_sibling );
    my $ternary = $next && $next->content eq '?';
    my $negated = $prev && $prev->isa('PPI::Token::Operator') && ( $prev->content eq '!' || $prev->content eq 'not' );
    return unless ( $negated || _left_ok( $prev, $ternary ) ) && _right_ok( $next, 0 );
    return unless $negated || $ternary || _boolean($word);
    return { first => $word, last => $end, name => 'is_ref', text => "is_ref$arg" };
}

sub _found ( $first, $last, $type, $arg, $negate ) {
    my $name = $PLAIN{$type};
    return { first => $first, last => $last, name => $name, text => ( $negate ? '!' : q{} ) . "$name$arg" };
}

# The argument of `ref`, with parentheses, and its last element.
sub _argument ($word) {
    my $next = $word->snext_sibling;
    return ( $next->schildren ? $next->content : '($_)', $next ) if $next && $next->isa('PPI::Structure::List');
    return ( '($_)', $word )
        if !$next
        || ( $next->isa('PPI::Token::Structure') && $next->content eq ';' )
        || ( $next->isa('PPI::Token::Operator')
        && ( $LOGICAL{ $next->content } || $next->content =~ /\A(?:eq|ne)\z/ ) );
    return unless ( $next->isa('PPI::Token::Symbol') || $next->isa('PPI::Token::Magic') ) && $next->content =~ /\A\$\w/;

    my $end = $next;
    while ( my $after = $end->snext_sibling ) {
        if ( $after->isa('PPI::Structure::Subscript') ) { $end = $after; next }
        last unless $after->isa('PPI::Token::Operator') && $after->content eq '->';
        my $target = $after->snext_sibling or last;
        last unless $target->isa('PPI::Structure::Subscript') || $target->isa('PPI::Token::Word');
        $end = $target;
        my $list = $target->isa('PPI::Token::Word') && $target->snext_sibling;
        $end = $list if $list && $list->isa('PPI::Structure::List');
    }
    my $text = q{};
    for ( my $el = $next ; ; $el = $el->next_sibling ) {
        $text .= $el->content;
        last if $el == $end;
    }
    return ( "($text)", $end );
}

# The type when $op is eq or ne and $lit a string naming one in %PLAIN.
sub _compare ( $op, $lit ) {
    return unless $op  && $op->isa('PPI::Token::Operator') && $op->content =~ /\A(?:eq|ne)\z/;
    return unless $lit && $lit->isa('PPI::Token::Quote')   && is_constant_string($lit);
    return $PLAIN{ $lit->string } && $lit->string;
}

# Whether $prev, the element left of the check, binds looser than `ref`.
# $wide adds return, assignment, comma and ?:, safe only when the check's
# value is a boolean already, as with eq or before ?.
sub _left_ok ( $prev, $wide ) {
    return 1 unless $prev;
    my $content = $prev->content;
    return $POSTFIX{$content} || ( $wide && $content eq 'return' ) if $prev->isa('PPI::Token::Word');
    return 0 unless $prev->isa('PPI::Token::Operator');
    return $LOGICAL{$content} || $content eq 'not' || ( $wide && ( $WIDE{$content} || $content =~ $ASSIGN ) );
}

# Whether $next, the element right of the check, binds looser than it. $wide
# adds comma, ?: and statement modifiers; without it only ? is added.
sub _right_ok ( $next, $wide ) {
    return 1 unless $next;
    my $content = $next->content;
    return $content eq ';' if $next->isa('PPI::Token::Structure');
    return $wide && $MODIFIER{$content} if $next->isa('PPI::Token::Word');
    return 0 unless $next->isa('PPI::Token::Operator');
    return $LOGICAL{$content} || ( $wide ? $WIDE{$content} : $content eq '?' );
}

# Whether `ref` is a condition or a logical part of one: in a condition
# _whole_condition accepts, or after a postfix if/unless/while/until. An
# assignment or comma there would make its string value escape.
sub _boolean ($word) {
    my $cond = _whole_condition( $word->parent->parent );
    my @part = ($word);
    for ( my $el = $word->sprevious_sibling ; $el ; $el = $el->sprevious_sibling ) {
        if ( $el->isa('PPI::Token::Word') && $POSTFIX{ $el->content } ) { $cond = 1; last }
        unshift @part, $el;
    }
    for ( my $el = $word->snext_sibling ; $el && $el->content ne '?' ; $el = $el->snext_sibling ) {
        push @part, $el;
    }
    return 0 unless $cond;
    return !grep { $_->isa('PPI::Token::Operator') && $_->content =~ /\A(?:,|=>)\z|$ASSIGN/ } @part;
}

# PPI makes a Condition of the parens after a postfix if even when an
# operator follows them, as in `if (ref $x) eq 'HASH'`.
sub _whole_condition ($node) {
    return 0 unless $node && $node->isa('PPI::Structure::Condition');
    my $next = $node->snext_sibling;
    return !$next || $next->isa('PPI::Structure::Block') || $next->content eq ';';
}

sub _has_comment ( $first, $last ) {
    my $stop = $last->isa('PPI::Node') ? $last->last_token : $last;
    for ( my $token = $first ; $token && $token != $stop ; $token = $token->next_token ) {
        return 1 if $token->isa('PPI::Token::Comment');
    }
    return 0;
}

# How the fix imports @names into $region's package: { words, names } to
# extend a qw list, { after, names } to add a line, or undef when it cannot.
sub _import ( $region, @names ) {
    my @includes = grep { ( $_->module // q{} ) eq 'Ref::Util' } package_includes($region);
    return if grep { ( $_->type // q{} ) eq 'no' } @includes;
    my @uses = grep { ( $_->type // q{} ) eq 'use' } @includes;
    if (@uses) {
        my @lists;
        for my $use (@uses) {
            my @args = $use->arguments;
            return unless @args == 1 && $args[0]->isa('PPI::Token::QuoteLike::Words') && $args[0]->literal;
            push @lists, $args[0];
        }
        my %have = map { $_ => 1 } map { $_->literal } @lists;
        return { words => $lists[0], names => [] } if $have{':all'};
        return { words => $lists[0], names => [ grep { !$have{$_} } @names ] };
    }
    my $after;
    for my $statement ( package_statements($region) ) {
        last unless $statement->isa('PPI::Statement::Include');
        $after = $statement if $statement->type eq 'use' || $statement->type eq 'no';
    }
    $after //= $region if $region->isa('PPI::Statement::Package') && !package_block($region);
    return unless $after && insert_point($after);
    return { after => $after, names => \@names };
}

# Adds @names to a qw list next to its words, with the spacing the list
# already uses: in sorted position when the list is sorted, else at the end.
sub _extend ( $fix, $words, @names ) {
    my $base = $fix->source->start_of($words);
    $words->content =~ /\Aqw\s*./s;
    my $open = $+[0];
    my $body = substr $words->content, $open, -1;
    my @at;
    push @at, [ $base + $open + $-[2], $base + $open + $+[2], $2, length $1 ? $1 : q{ } ] while $body =~ /(\s*)(\S+)/g;
    my @have   = map { $_->[2] } @at;
    my $sorted = join( ' ', @have ) eq join( ' ', sort @have );
    my ( %before, $after );

    for my $name (@names) {
        my ($next) = $sorted ? grep { $_->[2] gt $name } @at : ();
        if   ($next) { $before{ $next->[0] } .= "$name$next->[3]" }
        else         { $after                .= "$at[-1][3]$name" }
    }
    $fix->replace_range( $_, $_, $before{$_} ) for keys %before;
    $fix->replace_range( $at[-1][1], $at[-1][1], $after ) if defined $after;
    return;
}

1;

# ABSTRACT: U003 - ref type check has a Ref::Util function

__END__

=pod

=head1 DESCRIPTION

Reports C<ref ARG eq 'HASH'> and the like, and C<ref ARG> used as a boolean,
which L<Ref::Util> does with one call: C<is_plain_hashref(ARG)>,
C<is_ref(ARG)>. The unsafe fix rewrites the check and imports the function,
extending the package's C<use Ref::Util qw(...)> or adding one.

Not selected by default; select it with C<U> or C<U003>.

=cut
