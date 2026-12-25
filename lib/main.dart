import 'dart:async';

import 'package:flutter/material.dart';

void main() => runApp(const DevicesApp());

const kGreen = Color(0xFF1B735E);
const kGrey = Color(0xFF7A7A7A);

class DevicesApp extends StatelessWidget {
  const DevicesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Poppins',
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const ExploreScreen(),
    );
  }
}

class Product {
  final String name;
  final String price;
  final String image;
  final Color iconColor;

  const Product(this.name, this.price, this.image, {this.iconColor = kGreen});
}

const products = [
  Product('iPhone', '\$999.99', 'assets/images/iphone.png'),
  Product('MacBook', '\$1299.99', 'assets/images/macbook.png'),
  Product('iPad', '\$599.99', 'assets/images/ipad.png'),
  Product(
    'Apple Watch',
    '\$399.99',
    'assets/images/apple_watch.png',
    iconColor: Colors.black,
  ),
  Product('AirPods', '\$249.99', 'assets/images/airpods.png'),
  Product('PlayStation 5', '\$499.99', 'assets/images/playstation.png'),
];

enum LoadingStage { shimmer, cards, spinner }

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  LoadingStage _stage = LoadingStage.shimmer;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _runLoadingSequence();
  }

  void _runLoadingSequence() {
    _timer = Timer(const Duration(seconds: 2), () {
      setState(() => _stage = LoadingStage.cards);

      _timer = Timer(const Duration(seconds: 3), () {
        setState(() => _stage = LoadingStage.spinner);

        _timer = Timer(const Duration(seconds: 2), () {
          setState(() => _stage = LoadingStage.cards);
        });
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Widget _buildBody() {
    switch (_stage) {
      case LoadingStage.shimmer:
        return _StaggeredGrid(
          key: const ValueKey('shimmer'),
          itemBuilder: (_) => const ShimmerCard(),
        );
      case LoadingStage.spinner:
        return const Center(
          key: ValueKey('spinner'),
          child: CircularProgressIndicator(color: kGreen),
        );
      case LoadingStage.cards:
        return _StaggeredGrid(
          key: const ValueKey('cards'),
          itemBuilder: (i) => ProductCard(product: products[i]),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                const _TopBar(),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: _buildBody(),
                  ),
                ),
              ],
            ),
            const Positioned(
              left: 24,
              right: 24,
              bottom: 12,
              child: _SearchBar(),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(30, 12, 18, 16),
      child: SizedBox(
        height: 48,
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Text('Explore', style: TextStyle(fontSize: 23, color: kGrey)),
            Row(
              children: [
                IconButton(
                  onPressed: () {},
                  icon: Transform.flip(
                    flipX: true,
                    child: const Icon(Icons.send_to_mobile),
                  ),
                  color: Colors.black,
                ),
                const Spacer(),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.bookmark_border),
                  color: Colors.black,
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.shopping_cart_outlined),
                  color: Colors.black,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StaggeredGrid extends StatelessWidget {
  final Widget Function(int index) itemBuilder;

  const _StaggeredGrid({super.key, required this.itemBuilder});

  Widget _column(int start) {
    return Column(
      children: [
        for (int i = start; i < products.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 34),
            child: itemBuilder(i),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(38, 0, 38, 70),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _column(0)),
          const SizedBox(width: 26),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 24),
              child: _column(1),
            ),
          ),
        ],
      ),
    );
  }
}

class ProductCard extends StatefulWidget {
  final Product product;

  const ProductCard({super.key, required this.product});

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _saved = true;

  @override
  Widget build(BuildContext context) {
    final p = widget.product;

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: kGreen,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 4,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: AspectRatio(
                  aspectRatio: 141 / 164,
                  child: Image.asset(
                    p.image,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const ColoredBox(
                      color: Colors.black26,
                      child: Icon(
                        Icons.image_not_supported,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 6,
                right: 6,
                child: _CircleButton(
                  icon: _saved ? Icons.bookmark : Icons.bookmark_border,
                  color: p.iconColor,
                  onTap: () => setState(() => _saved = !_saved),
                ),
              ),
            ],
          ),
          SizedBox(
            height: 40,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 3),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              height: 1.3,
                            ),
                          ),
                          Text(
                            p.price,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(3),
                  child: _CircleButton(
                    icon: Icons.shopping_cart,
                    color: p.name == 'iPad' ? Colors.black : kGreen,
                    onTap: () {},
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _CircleButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 19,
        height: 19,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 12, color: color),
      ),
    );
  }
}

class ShimmerCard extends StatelessWidget {
  const ShimmerCard({super.key});

  Widget _box({double? width, required double height, double radius = 4}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F4F4),
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F000000),
            blurRadius: 4,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          Shimmer(
            child: Column(
              children: [
                AspectRatio(
                  aspectRatio: 141 / 164,
                  child: _box(height: 0, radius: 8),
                ),
                SizedBox(
                  height: 40,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 3, bottom: 4),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _box(width: 80, height: 12),
                            const SizedBox(height: 6),
                            _box(width: 50, height: 9),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Padding(
                        padding: const EdgeInsets.all(3),
                        child: _box(width: 19, height: 19, radius: 10),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Positioned(
            top: 6,
            right: 6,
            child: _box(width: 19, height: 19, radius: 10),
          ),
        ],
      ),
    );
  }
}

class Shimmer extends StatefulWidget {
  final Widget child;

  const Shimmer({super.key, required this.child});

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (_, child) => ShaderMask(
        blendMode: BlendMode.srcATop,
        shaderCallback: (bounds) => LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: const [
            Color(0xFFDDDDDD),
            Color(0xFFF5F5F5),
            Color(0xFFDDDDDD),
          ],
          stops: const [0.3, 0.5, 0.7],
          transform: _SlideGradient(_controller.value * 2 - 1),
        ).createShader(bounds),
        child: child,
      ),
    );
  }
}

class _SlideGradient extends GradientTransform {
  final double percent;

  const _SlideGradient(this.percent);

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(bounds.width * percent, 0, 0);
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 55,
      padding: const EdgeInsets.only(left: 20, right: 6),
      decoration: BoxDecoration(
        color: kGreen,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 4,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const Expanded(
            child: TextField(
              style: TextStyle(color: Colors.white),
              cursorColor: Colors.white,
              decoration: InputDecoration(
                hintText: 'Find Device...',
                hintStyle: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w300,
                ),
                border: InputBorder.none,
              ),
            ),
          ),
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: IconButton(
              onPressed: () {},
              padding: EdgeInsets.zero,
              icon: Transform.flip(
                flipX: true,
                child: const Icon(Icons.search, color: kGreen, size: 32),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
