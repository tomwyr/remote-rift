// @dart = 3.12

import 'dart:async';

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:universal_web/web.dart';

import '../data/site_info.dart';

part 'navbar.g.dart';

@client
class Navbar extends StatefulComponent {
  const Navbar({this.actions = const [], this.showSeparator = false, super.key});

  final List<NavbarAction> actions;
  final bool showSeparator;

  @override
  State<Navbar> createState() => _NavbarState();
}

@JsonSerializable()
class NavbarAction {
  NavbarAction({required this.label, required this.href, this.prominent = false});

  final String label;
  final String href;
  final bool prominent;

  @decoder
  factory NavbarAction.fromJson(Map<String, dynamic> json) => _$NavbarActionFromJson(json);

  @encoder
  Map<String, dynamic> toJson() => _$NavbarActionToJson(this);
}

class _NavbarState extends State<Navbar> {
  bool _menuOpen = false;
  StreamSubscription<MouseEvent>? _documentClickSubscription;

  @override
  void initState() {
    super.initState();

    if (kIsWeb) {
      _documentClickSubscription = EventStreamProviders.clickEvent
          .forTarget(document)
          .listen(
            _closeMenuWhenClickingOutside,
          );
    }
  }

  @override
  void dispose() {
    _documentClickSubscription?.cancel();
    super.dispose();
  }

  void _closeMenuWhenClickingOutside(MouseEvent event) {
    if (!_menuOpen) {
      return;
    }

    final navbar = document.querySelector('#site-navigation');
    if (navbar?.contains(event.target as Node?) ?? false) {
      return;
    }

    setState(() => _menuOpen = false);
  }

  @override
  Component build(BuildContext context) {
    final separatorClasses = component.showSeparator
        ? 'relative after:pointer-events-none after:absolute after:inset-x-0 after:bottom-0 after:border-b after:border-gold/70'
        : null;

    return div(classes: separatorClasses, [_buildNavigation()]);
  }

  Component _buildNavigation() => nav(
    id: 'site-navigation',
    classes:
        'relative z-20 mx-auto flex max-w-304 items-center justify-between gap-4 px-6 py-[1.2rem] max-[800px]:py-4',
    [
      a(
        href: './#top',
        classes:
            'inline-flex min-h-10 items-center gap-[.6rem] font-bold tracking-[.06em] no-underline max-[800px]:min-h-11',
        [
          img(src: 'images/branding/logo.png', alt: '', classes: 'size-9 object-contain'),
          span(classes: 'font-medium', [.text(siteInfo.title)]),
        ],
      ),
      if (component.actions.isNotEmpty)
        div(
          classes: 'group',
          [
            button(
              classes:
                  'hidden size-11 cursor-pointer items-center justify-center border border-gold bg-navy text-highlight max-[800px]:flex',
              type: ButtonType.button,
              onClick: () => setState(() => _menuOpen = !_menuOpen),
              attributes: {'aria-label': 'Navigation menu', 'aria-expanded': '$_menuOpen'},
              [
                svg(
                  viewBox: '0 0 24 24',
                  width: Unit.pixels(24),
                  height: Unit.pixels(24),
                  classes: 'fill-none stroke-current stroke-2',
                  attributes: const {'aria-hidden': 'true'},
                  [
                    path(d: 'M4 7h16M4 12h16M4 17h16', []),
                  ],
                ),
              ],
            ),
            div(
              classes:
                  'flex items-center gap-5 text-[.82rem] font-semibold tracking-[.06em] max-[800px]:absolute max-[800px]:top-[calc(100%+.25rem)] max-[800px]:right-6 max-[800px]:w-[min(18rem,calc(100vw-3rem))] max-[800px]:flex-col max-[800px]:items-stretch max-[800px]:gap-1 max-[800px]:border max-[800px]:border-gold max-[800px]:bg-navy max-[800px]:p-2 max-[800px]:text-highlight max-[800px]:shadow-[6px_6px_0_color-mix(in_srgb,var(--color-rift-blue)_34%,transparent)] max-[800px]:-translate-y-2 max-[800px]:opacity-0 max-[800px]:transition-[opacity,translate] max-[800px]:duration-200 ${_menuOpen ? 'max-[800px]:translate-y-0 max-[800px]:opacity-100 max-[800px]:pointer-events-auto' : 'max-[800px]:pointer-events-none'}',
              [
                for (final action in component.actions)
                  a(
                    href: action.href,
                    classes: action.prominent
                        ? 'border border-gold bg-navy px-[.85rem] py-[.55rem] text-highlight font-bold transition-colors duration-200 hover:border-navy hover:bg-gold hover:text-navy max-[800px]:p-3 max-[800px]:text-center'
                        : 'p-0 hover:text-gold hover:underline hover:decoration-2 hover:underline-offset-4 max-[800px]:p-3',
                    [.text(action.label)],
                  ),
              ],
            ),
          ],
        ),
    ],
  );
}
