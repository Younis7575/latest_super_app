class DecorationCategory {
  final String categoryName;
  final List<SubCategory> subCategories;

  DecorationCategory({required this.categoryName, required this.subCategories});
}

class SubCategory {
  final String name;
  final String imageUrl;  

  SubCategory({required this.name, required this.imageUrl});
}
