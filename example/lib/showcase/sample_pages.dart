import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:material_ui/material_ui.dart';

/// A list that scrolls under the bar and ends clear of it.
class _Page extends StatelessWidget {
  const _Page(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<double>(
    valueListenable: BottomBarScope.of(context).barHeight,
    builder: (context, barHeight, _) => ListView.separated(
      padding: EdgeInsets.fromLTRB(16, 8, 16, 16 + barHeight),
      itemCount: children.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, i) => children[i],
    ),
  );
}

/// Stand-in artwork: a gradient from the page's own colours and an icon.
class _Art extends StatelessWidget {
  const _Art(this.icon, {this.height, this.shift = 0});

  final IconData icon;
  final double? height;
  final int shift;

  @override
  Widget build(BuildContext context) {
    final base = HSLColor.fromColor(Theme.of(context).colorScheme.primary);
    Color tone(double hue, double lightness) => base
        .withHue((base.hue + hue + shift * 24) % 360)
        .withSaturation(0.55)
        .withLightness(lightness)
        .toColor();
    return Container(
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [tone(0, 0.62), tone(40, 0.38)],
        ),
      ),
      child: Center(child: Icon(icon, size: 40, color: Colors.white)),
    );
  }
}

Widget _heading(BuildContext context, String text) =>
    Text(text, style: Theme.of(context).textTheme.headlineSmall);

Widget _row(IconData icon, String title, String subtitle, [String? end]) =>
    ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(child: Icon(icon)),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: end == null
          ? null
          : Text(end, textDirection: TextDirection.ltr),
    );

class MusicPage extends StatelessWidget {
  const MusicPage({super.key});

  @override
  Widget build(BuildContext context) => _Page([
    _heading(context, 'Made for tonight'),
    for (var i = 0; i < 10; i++)
      Row(
        spacing: 12,
        children: [
          Expanded(child: _Art(Icons.album, height: 150, shift: i)),
          Expanded(child: _Art(Icons.graphic_eq, height: 150, shift: i + 4)),
        ],
      ),
  ]);
}

class ChatPage extends StatelessWidget {
  const ChatPage({super.key});

  @override
  Widget build(BuildContext context) => _Page([
    for (final (name, message, time) in const [
      ('Weekend hike', 'I can bring the map', '9:41'),
      ('Sam', 'See you at the station', '9:30'),
      ('Book club', 'Chapter four was a surprise', '8:12'),
      ('Noor', 'Sent you the photos', 'Mon'),
      ('Flatmates', 'Who has the spare key?', 'Mon'),
      ('Alex', 'Thanks, that worked', 'Sun'),
      ('Five-a-side', 'We need one more player', 'Sun'),
      ('Robin', 'Happy birthday!', 'Sat'),
      ('Garden', 'The tomatoes are ready', 'Fri'),
      ('Kim', 'Call me when you land', 'Fri'),
    ])
      _row(Icons.person, name, message, time),
  ]);
}

class ShopPage extends StatelessWidget {
  const ShopPage({super.key});

  @override
  Widget build(BuildContext context) => _Page([
    const _Art(Icons.chair_outlined, height: 300),
    _heading(context, 'Reading chair'),
    Text('\$48', style: Theme.of(context).textTheme.titleLarge),
    const Text(
      'A light oak frame with a woven seat. It folds flat, weighs four '
      'kilos and comes ready to use.',
    ),
    _row(Icons.local_shipping_outlined, 'Free delivery', 'In two days'),
    _row(Icons.undo, 'Free returns', 'For thirty days'),
  ]);
}

class MapsPage extends StatelessWidget {
  const MapsPage({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Map',
    child: CustomPaint(
      size: Size.infinite,
      painter: _MapPainter(Theme.of(context).brightness == Brightness.dark),
    ),
  );
}

class _MapPainter extends CustomPainter {
  const _MapPainter(this.dark);

  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    Paint line(int light, int dark, double width) => Paint()
      ..color = Color(this.dark ? dark : light)
      ..strokeWidth = width
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..clipRect(Offset.zero & size)
      ..drawColor(Color(dark ? 0xFF1F2630 : 0xFFECEFF1), BlendMode.src)
      ..drawPath(
        Path()
          ..moveTo(w, h * 0.05)
          ..quadraticBezierTo(w * 0.55, h * 0.2, w, h * 0.5),
        Paint()..color = Color(dark ? 0xFF16384F : 0xFFA9D6F0),
      )
      ..drawRRect(
        RRect.fromLTRBR(
          w * 0.08,
          h * 0.5,
          w * 0.42,
          h * 0.68,
          const Radius.circular(20),
        ),
        Paint()..color = Color(dark ? 0xFF24432F : 0xFFBFE3C0),
      );
    final street = line(0xFFFFFFFF, 0xFF364252, 9);
    for (var i = -2; i < 9; i++) {
      canvas
        ..drawLine(Offset(0, h * i / 8), Offset(w, h * (i + 1) / 8), street)
        ..drawLine(Offset(w * i / 5, 0), Offset(w * (i - 1) / 5, h), street);
    }
    final route = Path()
      ..moveTo(w * 0.2, h * 0.775)
      ..lineTo(w * 0.32, h * 0.29)
      ..lineTo(w * 0.7, h * 0.3375);
    canvas
      ..drawPath(route, line(0xFFFFFFFF, 0xFF0B1118, 12))
      ..drawPath(route, line(0xFF1A66D9, 0xFF6CA8FF, 7))
      ..drawCircle(
        Offset(w * 0.7, h * 0.3375),
        13,
        Paint()..color = const Color(0xFFD6293E),
      )
      ..drawCircle(
        Offset(w * 0.7, h * 0.3375),
        5,
        Paint()..color = Colors.white,
      );
  }

  @override
  bool shouldRepaint(_MapPainter oldDelegate) => dark != oldDelegate.dark;
}

class SocialPage extends StatelessWidget {
  const SocialPage({super.key});

  @override
  Widget build(BuildContext context) => _Page([
    for (final (i, (name, place)) in const [
      ('Mara', 'Up before the sun'),
      ('Theo', 'First snow of the year'),
      ('Ines', 'The long way home'),
      ('Jun', 'Market day'),
    ].indexed) ...[
      _row(Icons.person, name, place),
      _Art(Icons.landscape_outlined, height: 260, shift: i * 2),
    ],
  ]);
}

class VideoPage extends StatelessWidget {
  const VideoPage({super.key});

  @override
  Widget build(BuildContext context) => _Page([
    const AspectRatio(
      aspectRatio: 16 / 9,
      child: _Art(Icons.sailing, shift: 6),
    ),
    _heading(context, 'Sailing north'),
    const Text('Episode 4 · 12 minutes'),
    for (final (i, title) in const [
      'Into the fjord',
      'A night at anchor',
      'Fixing the sail',
      'The last harbour',
    ].indexed)
      Row(
        spacing: 12,
        children: [
          SizedBox(
            width: 128,
            child: _Art(Icons.play_arrow, height: 76, shift: i),
          ),
          Expanded(child: Text(title)),
        ],
      ),
  ]);
}

class BankingPage extends StatelessWidget {
  const BankingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _Page([
      Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: BorderRadius.circular(24),
        ),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: scheme.onPrimaryContainer),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Text('Everyday account'),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  '\$2,480.16',
                  maxLines: 1,
                  textDirection: TextDirection.ltr,
                  style: TextStyle(fontSize: 34),
                ),
              ),
            ],
          ),
        ),
      ),
      for (final (icon, title, day, amount) in const [
        (Icons.shopping_basket_outlined, 'Groceries', 'Today', '-\$42.10'),
        (Icons.work_outline, 'Salary', 'Today', '+\$1,900.00'),
        (Icons.train_outlined, 'Train ticket', 'Yesterday', '-\$12.40'),
        (Icons.local_cafe_outlined, 'Coffee', 'Yesterday', '-\$3.80'),
        (Icons.bolt_outlined, 'Electricity', 'Monday', '-\$61.00'),
        (Icons.home_outlined, 'Rent', 'Monday', '-\$820.00'),
        (Icons.movie_outlined, 'Cinema', 'Sunday', '-\$14.00'),
      ])
        _row(icon, title, day, amount),
    ]);
  }
}

class FitnessPage extends StatelessWidget {
  const FitnessPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _Page([
      Center(
        child: SizedBox.square(
          dimension: 220,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: 0.72,
                strokeWidth: 20,
                strokeAlign: CircularProgressIndicator.strokeAlignInside,
                strokeCap: StrokeCap.round,
                backgroundColor: scheme.primaryContainer,
                semanticsLabel: 'Daily goal',
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '72%',
                      maxLines: 1,
                      textDirection: TextDirection.ltr,
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      _row(Icons.directions_walk, 'Steps', '7,204 of 10,000'),
      _row(Icons.local_fire_department_outlined, 'Energy', '420 kcal'),
      _row(Icons.favorite_outline, 'Heart rate', '64 at rest'),
      _row(Icons.bedtime_outlined, 'Sleep', '7 h 20 min'),
      _row(Icons.water_drop_outlined, 'Water', '1.4 litres'),
    ]);
  }
}

class ReadingPage extends StatelessWidget {
  const ReadingPage({super.key});

  @override
  Widget build(BuildContext context) => _Page([
    _heading(context, 'The lighthouse keeper'),
    for (var i = 0; i < 10; i++)
      for (final text in const [
        'The lamp went out a little after three. Nobody on the island saw it, '
            'because nobody on the island was awake, and the sea did not mind.',
        'By the time the keeper had climbed the stairs, the fog was already '
            'inside. It sat on the glass like a cat and would not be moved.',
      ])
        Text(
          text,
          style: const TextStyle(
            fontFamily: 'Georgia',
            fontFamilyFallback: ['serif'],
            fontSize: 18,
            height: 1.6,
          ),
        ),
  ]);
}

class TravelPage extends StatelessWidget {
  const TravelPage({super.key});

  @override
  Widget build(BuildContext context) => _Page([
    _heading(context, 'Where next?'),
    for (final (i, (icon, title, subtitle)) in const [
      (Icons.beach_access, 'Quiet beaches', 'Four days from \$320'),
      (Icons.downhill_skiing, 'Mountain huts', 'A week from \$540'),
      (Icons.location_city, 'Old towns', 'A weekend from \$180'),
      (Icons.forest, 'Forest cabins', 'Three days from \$210'),
    ].indexed) ...[
      _Art(icon, height: 170, shift: i),
      _row(icon, title, subtitle),
    ],
  ]);
}
