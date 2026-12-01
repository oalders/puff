package Puff::Reporter::JSON;

use v5.36;

use JSON::PP             ();
use Puff::Reporter::Text ();

sub new ( $class, %args ) {
    return bless {}, $class;
}

sub report ( $self, $run, $out, $err ) {
    my @files = sort { $a->{file} cmp $b->{file} } @{ $run->{files} };
    Puff::Reporter::Text->report_errors( \@files, $err );
    my @items;
    for my $file (@files) {
        push @items, map { $self->violation_data($_) } @{ $file->{violations} };
    }
    print {$out} $self->escape_del( JSON::PP->new->canonical->pretty->ascii->encode( \@items ) );
    Puff::Reporter::Text->flush_or_die($out);
    return;
}

# The JSON-ready hash for one remaining violation; Puff::Reporter::JSONL
# uses it too.
sub violation_data ( $class, $v ) {
    return {
        code    => $v->code,
        message => $v->message,
        file    => $v->file,
        line    => $v->line + 0,
        column  => $v->column + 0,
        fix     => {
            safety    => $v->fix_safety,
            available => $v->fixable ? JSON::PP::true : JSON::PP::false,
            applied   => JSON::PP::false,
        },
    };
}

# JSON::PP's ascii option leaves DEL (0x7F) raw. In JSON it can only be
# inside a string, so writing it as \u007f keeps the output valid and free of
# control characters, as the text output is.
sub escape_del ( $class, $json ) {
    return $json =~ s/\x7F/\\u007f/gr;
}

1;

# ABSTRACT: Report results as JSON

__END__

=pod

=begin :prelude

=for test_synopsis my $run;

=end :prelude

=head1 SYNOPSIS

    Puff::Reporter::JSON->new->report( $run, \*STDOUT, \*STDERR );

=head1 DESCRIPTION

Prints a JSON array with one object per remaining violation, sorted by
file, line and column:

    { "code": "S002", "message": "...", "file": "lib/Foo.pm",
      "line": 12, "column": 5,
      "fix": { "safety": "unsafe", "available": true, "applied": false } }

C<safety> is the violation's fix safety (C<safe>, C<unsafe> or C<none>;
see L<Puff::Violation>);
C<available> says whether a fix is offered for this violation; C<applied>
is always false, because only violations that remain are listed. A
C<file> that is not valid UTF-8 has C<\xHH> escapes for its invalid bytes
(see L<Puff::Path>), so C<file> is a name to show, not always a path that
can be opened. The output is pure ASCII: every non-ASCII character, and
DEL, is written as a C<\u> escape. Give it a handle with an encoding layer
all the same. File errors go to the error handle.

C<< Puff::Reporter::JSON->violation_data($violation) >> returns the hash
above for one violation. C<< Puff::Reporter::JSON->escape_del($json) >>
returns encoded JSON with each DEL written as C<\u007f>.

=cut
