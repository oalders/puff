package Puff::Fix;

use v5.36;

sub new ( $class, %args ) {
    return bless { source => $args{source}, edits => [] }, $class;
}

sub edits  ($self) { $self->{edits} }
sub source ($self) { $self->{source} }

sub decline ( $class, $message = 'fix declined' ) {
    die Puff::Fix::Decline->new($message);
}

sub _check_no_heredoc ( $elem, $what ) {
    my $has = $elem->isa('PPI::Token::HereDoc')
        || ( $elem->isa('PPI::Node') && $elem->find_first('PPI::Token::HereDoc') );
    __PACKAGE__->decline("Cannot $what an element containing a heredoc") if $has;
    return;
}

sub _add ( $self, $start, $end, $text ) {
    push @{ $self->{edits} }, { start => $start, end => $end, text => $text };
    return;
}

sub replace_range ( $self, $start, $end, $text ) {
    $self->_add( $start, $end, $text );
}

sub replace ( $self, $elem, $text ) {
    _check_no_heredoc( $elem, 'replace' );
    my $src = $self->{source};
    $self->_add( $src->start_of($elem), $src->end_of($elem), $text );
}

sub insert_before ( $self, $elem, $text ) {
    _check_no_heredoc( $elem, 'insert before' );
    my $start = $self->{source}->start_of($elem);
    $self->_add( $start, $start, $text );
}

sub insert_after ( $self, $elem, $text ) {
    _check_no_heredoc( $elem, 'insert after' );
    my $end = $self->{source}->end_of($elem);
    $self->_add( $end, $end, $text );
}

sub delete ( $self, $elem ) {
    _check_no_heredoc( $elem, 'delete' );
    my $src = $self->{source};
    $self->_add( $src->start_of($elem), $src->end_of($elem), '' );
}

package    # hide from PAUSE: only thrown by Puff::Fix->decline
    Puff::Fix::Decline;

use v5.36;

use overload '""' => sub ( $self, @ ) { $self->{message} . "\n" }, fallback => 1;

sub new ( $class, $message ) {
    return bless { message => $message }, $class;
}

sub message ($self) { $self->{message} }

package Puff::Fix;

1;

# ABSTRACT: Rule-facing helpers that record text edits

__END__

=pod

=head1 DESCRIPTION

Records C<< {start, end, text} >> edits (character offsets) for one fix.
C<replace>, C<insert_before>, C<insert_after> and C<delete> take a PPI
element and decline (see below), with a message mentioning "heredoc", when
the element is or contains a C<PPI::Token::HereDoc>. C<replace_range> takes
raw offsets (use C<< $fix->source->start_of($elem) >> to find them) and does
no such check.

C<< Puff::Fix->decline($message) >> dies with a C<Puff::Fix::Decline>
object (C<message> returns the text; it stringifies to it). The engine
treats that as the rule declining to fix the violation: no error, the
file's other fixes still apply. Any other exception from a rule's C<fix> is
an error.


The methods a rule's C<fix> calls are documented in
L<Puff::Rule/"Puff::Fix object">; C<new> and C<edits> are for the engine.

=for Pod::Coverage new edits source decline replace_range replace insert_before insert_after delete

=cut
