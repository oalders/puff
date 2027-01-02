package Puff::Source;

use v5.36;

use Encode     ();
use Path::Tiny qw( path );

my $BOM = "\xEF\xBB\xBF";

# from_file and write_file die with messages that hold the raw $path bytes:
# pass them through Puff::Path::display_name before showing them.
sub from_file ( $class, $path ) {
    my $bytes = eval { path($path)->slurp_raw };
    die "Cannot read $path: " . ( "$@" =~ s/ at \S+ line \d+\.?\s*\z|\s+\z//r ) . "\n" unless defined $bytes;

    my $has_bom = $bytes =~ s/\A\Q$BOM\E//;
    my ( $text, $encoding );
    my $copy = $bytes;
    if ( defined( my $decoded = eval { Encode::decode( 'UTF-8', $copy, Encode::FB_CROAK ) } ) ) {
        ( $text, $encoding ) = ( $decoded, 'UTF-8' );
    }
    else {
        ( $text, $encoding ) = ( Encode::decode( 'ISO-8859-1', $bytes ), 'ISO-8859-1' );
    }

    return $class->_new( $text, encoding => $encoding, bom => $has_bom );
}

sub from_string ( $class, $text ) {
    return $class->_new( $text, encoding => 'UTF-8', bom => 0 );
}

sub _new ( $class, $text, %args ) {
    my @line_starts = ( undef, 0 );    # 1-based lines
    while ( $text =~ /\n/g ) {
        push @line_starts, pos $text;
    }
    return bless {
        %args,
        text        => $text,
        line_starts => \@line_starts,
        has_cr      => ( $text =~ /\r/ ? 1 : 0 ),
    }, $class;
}

sub text     ($self) { $self->{text} }
sub has_cr   ($self) { $self->{has_cr} }
sub encoding ($self) { $self->{encoding} }

sub offset_of_location ( $self, $line, $rowchar ) {
    my $start = $self->{line_starts}[$line];
    die "Line $line is outside the source\n" unless defined $start;
    return $start + $rowchar - 1;
}

sub start_of ( $self, $elem ) {
    my $token = $elem->isa('PPI::Token') ? $elem : $elem->first_token;
    my $loc   = $token->location
        or die "PPI element has no location; call index_locations first\n";
    return $self->offset_of_location( $loc->[0], $loc->[1] );
}

sub end_of ( $self, $elem ) {
    my $token = $elem->isa('PPI::Token') ? $elem : $elem->last_token;
    return $self->start_of($token) + length $token->content;
}

sub encode ( $self, $text ) {
    my $bytes = eval { Encode::encode( $self->{encoding}, $text, Encode::FB_CROAK | Encode::LEAVE_SRC ) };
    die "Cannot encode the fixed text as $self->{encoding}: " . ( "$@" =~ s/ at \S+ line \d+\.?\s*\z|\s+\z//r ) . "\n"
        unless defined $bytes;
    return $self->{bom} ? $BOM . $bytes : $bytes;
}

sub write_file ( $self, $path, $text ) {
    my $bytes     = $self->encode($text);
    my $file      = path($path)->realpath;                                  # replace a symlink's target, not the link
    my $mode      = ( stat "$file" )[2];
    my $tmp       = $file->sibling( '.' . $file->basename . ".puff-$$" );
    my $old_umask = umask oct('077');                     # a private original must never exist as a world-readable copy
    my $ok        = eval { $tmp->spew_raw($bytes); 1 };
    umask $old_umask;
    $ok or do {
        my $err = "$@" =~ s/ at \S+ line \d+\.?\s*\z|\s+\z//r;
        $tmp->remove;
        die "Cannot write $path: $err\n";
    };
    if ( defined $mode ) {
        chmod( $mode & oct('7777'), "$tmp" ) or do {
            my $err = $!;
            $tmp->remove;
            die "Cannot write $path: $err\n";
        };
    }
    rename( "$tmp", "$file" ) or do {
        my $err = $!;
        $tmp->remove;
        die "Cannot write $path: $err\n";
    };
    return;
}

1;

# ABSTRACT: Source text of one file, with offsets for PPI locations

__END__

=pod

=head1 DESCRIPTION

Reads a file, decodes it (UTF-8, falling back to Latin-1), strips a BOM and
maps PPI C<(line, rowchar)> locations to character offsets in the decoded
text. Writing goes back through the original encoding, atomically (a temp
file in the same directory, renamed over the original), keeping the file's
permission bits. The temp file is created owner-only, and C<write_file> dies
if the permission bits cannot be applied. A symlink is followed: its target is replaced and the link
is left alone. Ownership and hard links are not preserved. C<encode> (and so
C<write_file>) dies if the text has a character the original encoding cannot
represent.

C<has_cr> is true when the text contains a carriage return anywhere (CRLF or
lone CR line endings); the engine does not fix such files.

PPI must be given exactly C<< $source->text >> for offsets to line up.

=head1 METHODS

A rule's C<fix> reaches the source through C<< $fix->source >>, mostly for
C<start_of> and C<end_of>.

=head2 start_of

    my $offset = $source->start_of($elem);

The character offset where a PPI element starts.

=head2 end_of

The character offset just after a PPI element ends.

=head2 offset_of_location

    my $offset = $source->offset_of_location( $line, $rowchar );

The character offset of a PPI C<(line, rowchar)> location.

=head2 text

The decoded text.

=head2 has_cr

True when the text contains a carriage return.

=head2 encoding

C<UTF-8> or C<ISO-8859-1>: the encoding the text was read in.

=head2 from_file

Reads and decodes C<$path>. Used by the engine, as are the methods below.

=head2 from_string

Wraps already-decoded text, as UTF-8.

=head2 encode

C<$text> as bytes in the original encoding, BOM included.

=head2 write_file

Writes C<$text> to C<$path> as described above.

=cut
