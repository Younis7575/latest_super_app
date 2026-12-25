import 'package:fuodz/Interior_Design/data/interior_api.dart';
import 'package:fuodz/Interior_Design/model/decoration_category.dart';
import 'package:get/get.dart';

class InteriorDesignController extends GetxController {
  var categories = <DecorationCategory>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchCategories();
    _useServer();
    ever(InteriorApi.data, (_) => _useServer());
  }

  void _useServer() {
    final designs = InteriorApi.list('designs');
    if (designs == null) return;
    categories.value = [
      for (final d in designs)
        DecorationCategory(categoryName: d['name'], subCategories: [
          for (final i in d['items']) SubCategory(name: i['name'], imageUrl: i['image']),
        ]),
    ];
  }

  void fetchCategories() {
    categories.value = [
      DecorationCategory(
        categoryName: 'Room Decoration',
        subCategories: [
          SubCategory(
              name: 'Wall Art',
              imageUrl:'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Lighting Fixtures',
              imageUrl:
                  'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Curtains & Blinds',
              imageUrl:
                  'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Rugs & Carpets',
              imageUrl:
                  'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Furniture Accents',
              imageUrl:
                  'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
        ],
      ),
      DecorationCategory(
        categoryName: 'Room Decoration',
        subCategories: [
          SubCategory(
              name: 'Wall Art', 
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Lighting Fixtures',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Curtains & Blinds',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Rugs & Carpets',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Furniture Accents',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
        ],
      ),
      DecorationCategory(
        categoryName: 'Living Room Decoration',
        subCategories: [
          SubCategory(
              name: 'Sofa Covers',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Coffee Tables',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Throw Pillows',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Wall Mirrors',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Decorative Shelves',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
        ],
      ),
      DecorationCategory(
        categoryName: 'Bedroom Decoration',
        subCategories: [
          SubCategory(
              name: 'Bedside Lamps',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Headboards',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Bed Canopies',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Closet Organizers',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Bedspreads & Throws',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
        ],
      ),
      DecorationCategory(
        categoryName: 'Kitchen Decoration',
        subCategories: [
          SubCategory(
              name: 'Countertop Décor',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Wall Racks',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Table Runners',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Spice Jars & Holders',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Wall Clocks',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
        ],
      ),
      DecorationCategory(
        categoryName: 'Bathroom Decoration',
        subCategories: [
          SubCategory(
              name: 'Shower Curtains',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Bathroom Mirrors',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Soap Dispensers',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Towel Racks',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Bath Mats', 
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
        ],
      ),
      DecorationCategory(
        categoryName: 'Office Decoration',
        subCategories: [
          SubCategory(
              name: 'Desk Organizers',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Wall Art & Frames',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Desk Lamps',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Indoor Plants',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Bookcases', imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
        ],
      ),
      DecorationCategory(
        categoryName: 'Outdoor Decoration',
        subCategories: [
          SubCategory(
              name: 'Garden Lights',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Outdoor Rugs',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Hanging Planters',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Patio Furniture',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Garden Sculptures',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
        ],
      ),
      DecorationCategory(
        categoryName: 'Dining Room Decoration',
        subCategories: [
          SubCategory(
              name: 'Dining Table Centerpieces',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Candle Holders',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Wall Plates',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Dining Chair Covers',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Sideboards',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
        ],
      ),
      DecorationCategory(
        categoryName: 'Kids Room Decoration',
        subCategories: [
          SubCategory(
              name: 'Toy Storage',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Wall Stickers',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Bunk Beds', imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Study Desks',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Soft Lighting',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
        ],
      ),
      DecorationCategory(
        categoryName: 'Hallway Decoration',
        subCategories: [
          SubCategory(
              name: 'Wall Hooks',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Entryway Benches',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Console Tables',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Decorative Mats',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
          SubCategory(
              name: 'Framed Photos',
              imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3Wkn2ZrDwNU0dYYV7gbMGtqNPTKjnoBq6LA&s'),
        ],
      ),

      // Add other categories similarly
    ];
  }
}
