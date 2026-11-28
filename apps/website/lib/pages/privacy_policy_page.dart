import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../components/footer.dart';
import '../components/navbar.dart';
import '../models/footer_link.dart';

class const PrivacyPolicyPage({super.key}) extends StatelessComponent {
  static const _headingClasses =
      'mt-10 border-t border-gold/70 pt-8 font-serif text-2xl leading-tight font-bold';
  // Fade in the second pixel to avoid rounding the line height during painting.
  static const _linkClasses =
      'box-decoration-clone pb-0.5 text-rift-blue '
      'shadow-[inset_0_-1px_var(--color-gold),inset_0_-2px_transparent] '
      'transition-shadow duration-1000 ease-[ease] '
      'hover:shadow-[inset_0_-1px_var(--color-gold),inset_0_-2px_var(--color-gold)]';

  @override
  Component build(BuildContext context) => div(classes: 'flex min-h-screen flex-col', [
    header([const Navbar(showSeparator: true)]),
    main_(classes: 'mx-auto w-full max-w-[48rem] grow px-6 pt-12 pb-16 sm:pt-16 sm:pb-20', [
      h1(
        classes: 'font-serif text-[clamp(2.25rem,6vw,3.25rem)] leading-[1.06] font-bold tracking-[-.035em] text-balance',
        [.text('Remote Rift Privacy Policy')],
      ),
      p(classes: 'mt-5 text-[1.15rem]', [
        .text('This policy explains how Remote Rift handles your information.'),
      ]),
      p(classes: 'mt-4 text-sm text-navy/65', [
        .text('Last updated '),
        Component.element(
          tag: 'time',
          attributes: {'datetime': '2026-11-28'},
          children: [.text('November 28, 2026')],
        ),
        .text('.'),
      ]),
      h2(classes: _headingClasses, [.text('Local connection and game data')]),
      p(classes: 'mt-3', [
        .text(
          'Remote Rift finds your computer on your local network. On your computer, it uses a '
          'token from the League client to read lobby, queue, ready check, and champion select '
          'data and pass your commands to the game. The token stays on that computer. Your phone '
          'and computer exchange matchmaking data and commands over your local network.',
        ),
      ]),
      p(classes: 'mt-4', [
        .text(
          'This traffic stays between your phone and computer and is unencrypted. Use a trusted '
          'private network. Remote Rift does not require its own account, ask for your Riot '
          'password, or upload matchmaking data to a Remote Rift server. Riot Games handles '
          'your League account and gameplay under its ',
        ),
        a(
          href: 'https://www.riotgames.com/en/privacy-notice',
          classes: _linkClasses,
          [.text('privacy notice')],
        ),
        .text('.'),
      ]),
      p(classes: 'mt-4', [
        .text(
          'Remote Rift saves settings on your devices, including any custom League client file '
          'path you choose. If you enable the optional MCP integration, tools you connect can '
          'read matchmaking data and send commands. The connection token is stored securely on '
          'your computer. Your chosen tool may handle the data under its own privacy policy.',
        ),
      ]),
      h2(classes: _headingClasses, [.text('Optional diagnostics')]),
      p(classes: 'mt-3', [
        .text(
          'Diagnostic logging is off by default. If you turn it on, the app stores timestamps, '
          'the app version, a random identifier for that app run, and events such as connection '
          'results and errors. Logs stay on your device unless you choose to share or export them.',
        ),
      ]),
      p(classes: 'mt-4', [
        .text(
          'Each installation limits these logs to seven days and 2 MiB. You can turn logging off '
          "or clear logs in Settings. Clearing the app's storage also removes its saved settings. "
          'Clearing logs does not delete copies you shared. The updater can write a separate log '
          "of update events and errors to your computer's temporary folder, with no fixed "
          'deletion schedule.',
        ),
      ]),
      h2(classes: _headingClasses, [.text('Privacy questions')]),
      p(classes: 'mt-3', [
        .text(
          'Remote Rift does not include ads or analytics. It uses GitHub Releases to check for '
          'and download updates. GitHub receives your IP address with those requests. GitHub '
          "Pages also hosts this policy and logs visitors' IP addresses for security. See ",
        ),
        a(
          href: 'https://docs.github.com/en/site-policy/privacy-policies/github-general-privacy-statement',
          classes: _linkClasses,
          [.text("GitHub's privacy statement")],
        ),
        .text('.'),
      ]),
      // Confirm the support address and [RETENTION - TO CONFIRM] for messages and attachments.
      p(classes: 'mt-4', [
        .text(
          'For privacy questions or to ask us to delete information you sent, use the support '
          'email on the Remote Rift Google Play listing. If you contact us, we use your email '
          'address, message, and any files you send to respond to your request.',
        ),
      ]),
    ]),
    const Footer(
      links: [FooterLink(title: 'Home', url: './')],
    ),
  ]);
}
