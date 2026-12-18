package Puff::CLI;

use v5.36;

use App::Cmd::Setup -app;

use Puff::Config         ();
use Puff::Engine         ();
use Puff::Path           qw( display_error display_name );
use Puff::Reporter::Text ();
use Puff::Rules          ();

our $EXIT_CODE = 0;

sub main ($class) {

    # :utf8 rather than :encoding(UTF-8): the encoding layer drops write
    # errors (such as a full disk) for all but the last buffer, so the
    # reporters could not tell that output was lost.
    # Unlike that layer, :utf8 writes surrogates and non-characters as they
    # are rather than as \x{...} escapes; perl warns either way.
    binmode STDOUT, ':utf8';
    binmode STDERR, ':utf8';
    local $EXIT_CODE = 0;

    # Getopt::Long warns about an unknown option, quoting @ARGV.
    local $SIG{__WARN__} = sub ($warning) { warn _for_stderr("$warning") };
    my $ok    = eval { $class->run; 1 };
    my $error = $@;

    if ( !$ok ) {

        # Every fatal error is escaped here, like warnings above: it can
        # quote @ARGV (an unknown command), a path from the OS or the config
        # file.
        # Escaping a part that was escaped already changes nothing.
        $error = _for_stderr("$error");
        print STDERR $error =~ /\n\z/ ? $error : "$error\n";
        return 2;
    }
    return $EXIT_CODE;
}

# A fatal error or warning, escaped, with every line after the first
# indented as in Puff::Reporter::Text->error_line, so a newline in @ARGV or a
# warning cannot start a line that passes for a violation.
sub _for_stderr ($text) {
    return Puff::Reporter::Text->indent_lines( display_error($text) );
}

# App::Cmd prints an unknown command's usage to STDOUT and exits 1 from an
# END block; puff treats it as a usage error (STDERR, exit 2) instead.
sub get_command ( $self, @args ) {
    my ( $cmd, $opt, @rest ) = $self->SUPER::get_command(@args);
    die "Unrecognized command: $cmd\n" if defined $cmd && !$self->plugin_for($cmd);
    return ( $cmd, $opt, @rest );
}

sub config_opt_spec ($class) {
    return (
        [ 'config=s', 'read this config file instead of ./.puff.toml' ],
        [ 'no-config', 'ignore config files' ],
    );
}

# Loads the config and every rule class; dies on any error.
sub load_config ( $class, $opt, %cli ) {
    my $config = Puff::Config->load( path => $opt->config, no_config => $opt->no_config, cli => \%cli );
    warn "puff: rule-paths '" . display_name($_) . "' runs code from that directory; use --no-config to skip it\n"
        for @{ $config->rule_paths };
    my @classes = Puff::Rules->load( rule_paths => $config->rule_paths );
    return ( $config, \@classes );
}

sub rule_info ( $class, $classes ) {
    my @rules = map {
        +{
            code       => $_->code,
            summary    => $_->summary,
            fix_safety => $_->fix_safety,
            cwe        => [ $_->cwe ],
            class      => $_,
        }
    } @$classes;
    my @builtin = map { +{ %$_, fix_safety => 'none', cwe => [] } } Puff::Engine->builtin_rules_info;
    return ( @rules, @builtin );
}

1;

# ABSTRACT: The puff command-line application

__END__

=pod

=head1 SYNOPSIS

    exit Puff::CLI->main;

=head1 DESCRIPTION

An L<App::Cmd> application with the commands C<check>, C<rule> and C<rules>.
C<main> runs it and returns the exit code: the command's
C<$Puff::CLI::EXIT_CODE>, or 2 for any usage, config, rule-loading or
internal error, whose message goes to STDERR. Fatal errors and warnings
have their control, bidi and other invisible characters escaped (see
L<Puff::Path/display_error>), and every line after the first indented, so
they cannot pass for a violation line.

=cut
