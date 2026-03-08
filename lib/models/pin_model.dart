/// PinModel represents a Pinterest-style post (Pin).
/// It contains all the necessary data to display a pin in a grid or detail view.
class PinModel {
  // The URL of the image to be displayed.
  final String imageUrl;

  // The title of the pin.
  final String title;

  // A string representation of the number of saves (e.g., '1.2k').
  final String saves;

  // The aspect ratio of the image (width / height) used for staggered grid layouts.
  final double aspectRatio;

  // A list of tags associated with this pin for filtering and categorization.
  final List<String> tags;

  const PinModel({
    required this.imageUrl,
    required this.title,
    required this.saves,
    required this.aspectRatio,
    required this.tags,
  });

  /// A static list of sample pins with real curated image URLs per category.
  static List<PinModel> get samplePins {
    return [
      // ── For You (mixed highlights) ─────────────────────────────────
      PinModel(
        imageUrl: 'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=400',
        aspectRatio: 400 / 600,
        title: 'Dreamy Mountain Sunrise',
        saves: '8.4k',
        tags: ['For You', 'Aesthetic', 'Travel'],
      ),
      PinModel(
        imageUrl: 'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=400',
        aspectRatio: 400 / 533,
        title: 'Minimalist Morning Mood',
        saves: '3.2k',
        tags: ['For You', 'Aesthetic', 'Home'],
      ),
      PinModel(
        imageUrl: 'https://images.unsplash.com/photo-1468327768560-75b778cbb551?w=400',
        aspectRatio: 400 / 500,
        title: 'Fresh Flower Vibes',
        saves: '5.1k',
        tags: ['For You', 'Aesthetic'],
      ),

      // ── Home ──────────────────────────────────────────────────────
      PinModel(
        imageUrl: 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=400',
        aspectRatio: 400 / 500,
        title: 'Modern Sofa Corner',
        saves: '4.7k',
        tags: ['Home', 'Aesthetic'],
      ),
      PinModel(
        imageUrl: 'https://images.unsplash.com/photo-1567225557594-88d73e55f2cb?w=400',
        aspectRatio: 400 / 600,
        title: 'Cozy Reading Nook',
        saves: '2.1k',
        tags: ['Home', 'Aesthetic'],
      ),
      PinModel(
        imageUrl: 'https://images.unsplash.com/photo-1586023492125-27b2c045efd7?w=400',
        aspectRatio: 400 / 480,
        title: 'Scandinavian Bedroom',
        saves: '6.3k',
        tags: ['Home'],
      ),
      PinModel(
        imageUrl: 'https://images.unsplash.com/photo-1484101403633-562f891dc89a?w=400',
        aspectRatio: 400 / 550,
        title: 'Minimal White Kitchen',
        saves: '3.9k',
        tags: ['Home'],
      ),
      PinModel(
        imageUrl: 'https://images.unsplash.com/photo-1570129477492-45c003edd2be?w=400',
        aspectRatio: 400 / 460,
        title: 'Boho Living Room Decor',
        saves: '2.9k',
        tags: ['Home', 'Aesthetic'],
      ),
      PinModel(
        imageUrl: 'https://images.unsplash.com/photo-1493809842364-78817add7ffb?w=400',
        aspectRatio: 400 / 520,
        title: 'Modern Home Office',
        saves: '1.8k',
        tags: ['Home', 'DIY'],
      ),

      // ── Food ──────────────────────────────────────────────────────
      PinModel(
        imageUrl: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=400',
        aspectRatio: 400 / 480,
        title: 'Artisan Neapolitan Pizza',
        saves: '5.6k',
        tags: ['Food'],
      ),
      PinModel(
        imageUrl: 'https://images.unsplash.com/photo-1484723091739-30a097e8f929?w=400',
        aspectRatio: 400 / 440,
        title: 'Golden Syrup Pancakes',
        saves: '4.2k',
        tags: ['Food'],
      ),
      PinModel(
        imageUrl: 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=400',
        aspectRatio: 400 / 500,
        title: 'Healthy Grain Bowl',
        saves: '2.8k',
        tags: ['Food'],
      ),
      PinModel(
        imageUrl: 'https://images.unsplash.com/photo-1551024601-bec78aea704b?w=400',
        aspectRatio: 400 / 420,
        title: 'Lemon Drizzle Cake',
        saves: '3.3k',
        tags: ['Food'],
      ),
      PinModel(
        imageUrl: 'https://images.unsplash.com/photo-1473093295043-cdd812d0e601?w=400',
        aspectRatio: 400 / 560,
        title: 'Homemade Pasta Carbonara',
        saves: '6.1k',
        tags: ['Food',],
      ),
      PinModel(
        imageUrl: 'https://images.unsplash.com/photo-1498654896293-37aacf113fd9?w=400',
        aspectRatio: 400 / 400,
        title: 'Acai Berry Smoothie Bowl',
        saves: '1.9k',
        tags: ['Food'],
      ),

      // ── Fashion ───────────────────────────────────────────────────
      PinModel(
        imageUrl: 'https://images.unsplash.com/photo-1483985988355-763728e1935b?w=400',
        aspectRatio: 400 / 600,
        title: 'Summer Street Style',
        saves: '7.2k',
        tags: ['Fashion'],
      ),
      PinModel(
        imageUrl: 'https://images.unsplash.com/photo-1509631179647-0177331693ae?w=400',
        aspectRatio: 400 / 580,
        title: 'Neutral Tones OOTD',
        saves: '3.4k',
        tags: ['Fashion', 'Aesthetic'],
      ),
      PinModel(
        imageUrl: 'https://images.unsplash.com/photo-1490481651871-ab68de25d43d?w=400',
        aspectRatio: 400 / 500,
        title: 'Chic Minimalist Look',
        saves: '4.8k',
        tags: ['Fashion'],
      ),
      PinModel(
        imageUrl: 'https://images.unsplash.com/photo-1469334031218-e382a71b716b?w=400',
        aspectRatio: 400 / 540,
        title: 'Boho Layered Jewellery',
        saves: '2.6k',
        tags: ['Fashion', 'Aesthetic'],
      ),
      PinModel(
        imageUrl: 'https://images.unsplash.com/photo-1515886657613-9f3515b0c78f?w=400',
        aspectRatio: 400 / 520,
        title: 'Y2K Comeback Outfit',
        saves: '9.1k',
        tags: ['Fashion'],
      ),

      // ── Travel ────────────────────────────────────────────────────
      PinModel(
        imageUrl: 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=400',
        aspectRatio: 400 / 480,
        title: 'Turquoise Beach Paradise',
        saves: '9.8k',
        tags: ['Travel', 'Aesthetic'],
      ),
      PinModel(
        imageUrl: 'https://images.unsplash.com/photo-1519677100203-a0e668c92439?w=400',
        aspectRatio: 400 / 560,
        title: 'Santorini Blue Domes',
        saves: '11.2k',
        tags: ['Travel'],
      ),
      PinModel(
        imageUrl: 'https://images.unsplash.com/photo-1540959733332-eab4deabeeaf?w=400',
        aspectRatio: 400 / 500,
        title: 'Tokyo Neon Nights',
        saves: '7.4k',
        tags: ['Travel', 'Aesthetic'],
      ),
      PinModel(
        imageUrl: 'https://images.unsplash.com/photo-1528360983277-13d401cdc186?w=400',
        aspectRatio: 400 / 440,
        title: 'Bali Rice Terraces',
        saves: '6.5k',
        tags: ['Travel'],
      ),
      PinModel(
        imageUrl: 'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?w=400',
        aspectRatio: 400 / 520,
        title: 'Paris at Dusk',
        saves: '13.1k',
        tags: ['Travel', 'Aesthetic'],
      ),

      // ── DIY ───────────────────────────────────────────────────────
      PinModel(
        imageUrl: 'https://images.unsplash.com/photo-1530124566582-a618bc2615dc?w=400',
        aspectRatio: 400 / 500,
        title: 'Macramé Wall Hanging',
        saves: '3.8k',
        tags: ['DIY', 'Home', 'Aesthetic'],
      ),
      PinModel(
        imageUrl: 'https://images.unsplash.com/photo-1416339306562-f3d12fefd36f?w=400',
        aspectRatio: 400 / 580,
        title: 'Pressed Flower Frames',
        saves: '2.4k',
        tags: ['DIY', 'Aesthetic'],
      ),
      PinModel(
        imageUrl: 'https://images.unsplash.com/photo-1452860606245-08befc0ff44b?w=400',
        aspectRatio: 400 / 460,
        title: 'Upcycled Crate Shelves',
        saves: '1.7k',
        tags: ['DIY', 'Home'],
      ),
      PinModel(
        imageUrl: 'https://images.unsplash.com/photo-1513475382585-d06e58bcb0e0?w=400',
        aspectRatio: 400 / 540,
        title: 'Hand-painted Terracotta Pots',
        saves: '4.1k',
        tags: ['DIY', 'Home'],
      ),
      PinModel(
        imageUrl: 'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=400',
        aspectRatio: 400 / 480,
        title: 'DIY Candle Making Kit',
        saves: '5.2k',
        tags: ['DIY'],
      ),

      // ── Aesthetic ─────────────────────────────────────────────────
      PinModel(
        imageUrl: 'https://images.unsplash.com/photo-1470071459604-3b5ec3a7fe05?w=400',
        aspectRatio: 400 / 600,
        title: 'Foggy Forest Path',
        saves: '10.3k',
        tags: ['Aesthetic'],
      ),
      PinModel(
        imageUrl: 'https://images.unsplash.com/photo-1501854140801-50d01698950b?w=400',
        aspectRatio: 400 / 520,
        title: 'Golden Hour Meadow',
        saves: '8.9k',
        tags: ['Aesthetic', 'For You'],
      ),
      PinModel(
        imageUrl: 'https://images.unsplash.com/photo-1518020382113-a7e8fc38eac9?w=400',
        aspectRatio: 400 / 460,
        title: 'Dreamy Pastel Sky',
        saves: '6.7k',
        tags: ['Aesthetic'],
      ),
      PinModel(
        imageUrl: 'https://images.unsplash.com/photo-1525909002-1b05e0c869d8?w=400',
        aspectRatio: 400 / 500,
        title: 'Vintage Film Grain Edit',
        saves: '4.5k',
        tags: ['Aesthetic'],
      ),
      PinModel(
        imageUrl: 'https://images.unsplash.com/photo-1494438639946-1ebd1d20bf85?w=400',
        aspectRatio: 400 / 560,
        title: 'Neon Puddle Reflection',
        saves: '7.1k',
        tags: ['Aesthetic', 'For You'],
      ),
    ];
  }
}