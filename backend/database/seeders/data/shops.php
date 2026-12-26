<?php

/*
 * More demo shops for FillSeeder. App slug => shops: [name, or null for the first shop of that app, logo, cover, address, description, [category => [photo, items]]].
 * Item: name => [photo, price, sale price, unit or duration, description].
 */
return [
    'food' => [
        [null, '', '', '', 'Burgers, pizza and good coffee, made fresh after you order.', [
            'Burgers' => ['cat-burgers', [
                'Crispy Fried Chicken' => ['f-friedchicken', 8.5, 0, 'plate', 'Five crunchy strips with a creamy garlic dip.'],
                'Golden Fries' => ['f-fries', 2.8, 0, 'portion', 'Thin cut, salted and served hot.'],
                'Classic Hot Dog' => ['f-hotdog', 4.5, 3.9, 'piece', 'Grilled sausage in a soft bun with mustard.'],
            ]],
            'Pizza' => ['cat-pizza', [
                'Pepperoni Feast' => ['f-pepperoni', 12.5, 10.9, '12 inch', 'Double pepperoni, mozzarella and a stone-baked base.'],
                'Garden Veggie' => ['f-vegpizza', 11.5, 0, '12 inch', 'Olives, peppers, onion and tomato on a thin crust.'],
            ]],
            'Drinks' => ['cat-drinks', [
                'Strawberry Milkshake' => ['f-milkshake', 4.2, 0, '400 ml', 'Real strawberries, milk and vanilla ice cream.'],
                'Fresh Orange Juice' => ['f-juice', 3.4, 0, '300 ml', 'Pressed when you order, nothing added.'],
            ]],
        ]],
        ['Karahi House', 'f-curry', 'f-kebab', 'MM Alam Road, Gulberg, Lahore', 'Slow-cooked karahi, charcoal grill and bread straight from the tandoor.', [
            'Curry and karahi' => ['f-curry', [
                'Chicken Karahi' => ['f-curry', 9.5, 8.5, 'half', 'Tomatoes, ginger and green chilli, cooked in the wok and served bubbling.'],
                'Daal Tadka' => ['f-daal', 4.8, 0, 'bowl', 'Yellow lentils with a garlic and cumin tempering.'],
            ]],
            'Rice' => ['f-biryani', [
                'Chicken Biryani' => ['f-biryani', 6.5, 0, 'plate', 'Long grain rice layered with spiced chicken and a boiled egg.'],
                'Egg Fried Rice' => ['f-friedrice', 5.5, 0, 'plate', 'Wok-tossed with egg, vegetables and spring onion.'],
            ]],
            'Grill and bread' => ['f-kebab', [
                'Mixed Kebab Platter' => ['f-kebab', 14, 12.5, 'for two', 'Seekh, boti and malai kebabs with mint yogurt.'],
                'Garlic Naan' => ['f-naan', 1.2, 0, 'piece', 'Soft bread from the clay oven, brushed with garlic butter.'],
                'Vegetable Samosas' => ['f-samosa', 2.5, 0, '2 pieces', 'Crisp pastry with potato, peas and coriander.'],
            ]],
        ]],
        ['Noodle Street', 'f-ramen', 'f-sushi', 'Phase 5, DHA, Lahore', 'Asian kitchen with fresh noodles, dumplings and sushi rolls.', [
            'Noodles and soup' => ['f-noodles', [
                'Stir-fried Noodles' => ['f-noodles', 6.9, 0, 'bowl', 'Egg noodles with soy, sesame and crunchy vegetables.'],
                'Chicken Ramen' => ['f-ramen', 8.9, 7.9, 'bowl', 'Rich broth, soft egg and hand-pulled noodles.'],
                'Tomato Avocado Soup' => ['f-soup', 5.2, 0, 'bowl', 'Warm tomato soup with avocado and a little lime.'],
            ]],
            'Small plates' => ['f-dumplings', [
                'Steamed Dumplings' => ['f-dumplings', 5.8, 0, '8 pieces', 'Chicken filling with a sesame chilli dip.'],
                'Cucumber Maki' => ['f-sushi', 6.4, 0, '8 pieces', 'Fresh cucumber and seasoned rice, with soy and wasabi.'],
                'Honey Chicken Wings' => ['f-wings', 7.2, 6.2, '8 pieces', 'Sticky glaze of honey, garlic and soy.'],
            ]],
        ]],
        ['Bella Pasta', 'f-pasta', 'b-table', 'Mall Road, Lahore', 'A small Italian kitchen: pasta, grilled fish and steak.', [
            'Pasta' => ['f-pasta', [
                'Spaghetti Bolognese' => ['f-pasta', 9.2, 0, 'plate', 'Beef and tomato sauce that simmers for four hours.'],
                'Penne Alfredo' => ['f-alfredo', 8.8, 7.8, 'plate', 'Cream, parmesan and a hint of nutmeg.'],
                'Beef Lasagne' => ['f-lasagna', 9.8, 0, 'plate', 'Layers of pasta, beef and melted cheese.'],
            ]],
            'From the grill' => ['f-steak', [
                'Sirloin Steak' => ['f-steak', 17.5, 15, '250 g', 'With roast vegetables and pepper sauce.'],
                'Grilled Fish' => ['f-fish', 13.9, 0, 'whole', 'Marinated in lemon and chilli, with salad.'],
                'Greek Salad' => ['f-salad', 6.3, 0, 'bowl', 'Cucumber, tomato, olives and white cheese.'],
            ]],
        ]],
        ['Sweet Tooth', 'f-donut', 'f-cupcake', 'Johar Town, Lahore', 'Cakes, waffles and doughnuts baked every morning.', [
            'Cakes' => ['f-cake', [
                'Chocolate Fudge Cake' => ['f-cake', 4.6, 3.9, 'slice', 'Three layers with dark chocolate cream.'],
                'Blueberry Cheesecake' => ['f-cheesecake', 4.9, 0, 'slice', 'Baked cheesecake with a blueberry top.'],
                'Walnut Brownies' => ['f-brownie', 3.8, 0, '2 pieces', 'Soft in the middle, crisp at the edge.'],
                'Party Cupcakes' => ['f-cupcake', 7.5, 6.5, 'box of 4', 'Vanilla sponge with butter cream swirls.'],
            ]],
            'Hot and sweet' => ['f-waffle', [
                'Strawberry Waffles' => ['f-waffle', 5.9, 0, 'plate', 'Crisp waffles with fresh strawberries.'],
                'Fruit Pancakes' => ['f-pancakes', 5.5, 0, 'stack', 'Fluffy pancakes, banana, apple and honey.'],
                'Glazed Doughnuts' => ['f-donut', 6.8, 0, 'box of 6', 'Six flavours in one box.'],
                'Jam Cookies' => ['f-cookies', 3.2, 0, '8 pieces', 'Butter biscuits filled with berry jam.'],
            ]],
        ]],
        ['Green Bowl Café', 'f-smoothie', 'f-breakfast', 'Model Town, Lahore', 'Light meals, breakfast all day and cold-pressed drinks.', [
            'Breakfast' => ['f-breakfast', [
                'Full Breakfast' => ['f-breakfast', 7.4, 0, 'plate', 'Eggs, toast, beans and sausages.'],
                'Avocado Toast' => ['f-toast', 5.6, 4.9, 'plate', 'Sourdough, smashed avocado and fresh fruit.'],
                'Berry Oat Bowl' => ['f-oats', 4.9, 0, 'bowl', 'Warm oats, strawberries, banana and nuts.'],
                'Rainbow Fruit Bowl' => ['f-fruitbowl', 5.3, 0, 'bowl', 'Seasonal fruit on thick yogurt.'],
            ]],
            'Wraps and sandwiches' => ['f-sandwich', [
                'Toasted Club Sandwich' => ['f-sandwich', 5.7, 0, 'piece', 'Chicken, egg, tomato and lettuce.'],
                'Chicken Wrap' => ['f-wrap', 6.1, 5.3, 'piece', 'Grilled chicken, slaw and salsa on the side.'],
                'Beef Tacos' => ['f-tacos', 6.9, 0, '3 pieces', 'Soft shells with beef, lettuce and lime.'],
            ]],
            'Café' => ['f-latte', [
                'Caffè Latte' => ['f-latte', 3.3, 0, 'cup', 'Double espresso and silky milk.'],
                'Karak Tea' => ['f-tea', 1.5, 0, 'cup', 'Strong tea boiled with milk and cardamom.'],
                'Cold Brew Coffee' => ['f-icedcoffee', 3.6, 0, '350 ml', 'Steeped for 16 hours, served over ice.'],
                'Mango Smoothie' => ['f-smoothie', 3.9, 0, '350 ml', 'Mango, papaya and a spoon of yogurt.'],
                'Mint Lemonade' => ['f-mint', 2.6, 0, '350 ml', 'Crushed ice, lemon and a handful of mint.'],
            ]],
        ]],
    ],
    'commerce' => [
        [null, '', '', '', 'Clothes, gadgets and things for the home, all in one place.', [
            'Fashion' => ['cat-fashion', [
                'White Cotton T-shirt' => ['c-tshirt', 12, 9.5, 'piece', 'Heavy cotton, regular fit. Sizes S to XXL.'],
                'Slim Blue Jeans' => ['c-jeans', 34, 0, 'piece', 'Stretch denim with five pockets.'],
                'Leather Jacket' => ['c-jacket', 119, 95, 'piece', 'Soft leather with a zip front and lined inside.'],
                'Canvas Backpack' => ['c-backpack', 39, 0, '22 litres', 'Padded laptop sleeve and two side pockets.'],
            ]],
            'Electronics' => ['cat-electronics', [
                'Slim Laptop 14"' => ['c-laptop', 649, 599, '16 GB, 512 GB', 'Light metal body and up to 12 hours on one charge.'],
                'Smart Watch' => ['c-smartwatch', 89, 0, 'piece', 'Heart rate, sleep and 50 m water resistance.'],
                'Wireless Earbuds' => ['c-earbuds', 45, 36, 'pair', 'Noise reduction and a 24-hour charging case.'],
                '4K Smart TV 50"' => ['c-tv', 420, 385, 'piece', 'Bright picture with all the popular apps built in.'],
            ]],
            'Home' => ['cat-home', [
                'Roman Wall Clock' => ['c-clock2', 24, 0, '40 cm', 'Quiet movement, metal frame.'],
                'Green Dinner Set' => ['c-plates', 48, 39, '12 pieces', 'Stoneware plates and bowls, dishwasher safe.'],
                'Scented Candles' => ['c-candle', 14, 0, 'set of 3', 'Rose scent, burns for 30 hours each.'],
            ]],
        ]],
        ['Style Studio', 'c-dress', 'c-jacket2', 'Liberty Market, Lahore', 'New season clothes, shoes and bags for women and men.', [
            'Women' => ['c-dress', [
                'Red Evening Dress' => ['c-dress', 74, 62, 'piece', 'Flowing chiffon with a fitted waist.'],
                'White Summer Dress' => ['c-dress2', 46, 0, 'piece', 'Light cotton with an off-shoulder neck.'],
                'Orange Leather Handbag' => ['c-bag3', 89, 0, 'piece', 'Woven front, short handle and shoulder strap.'],
                'Red Tote Bag' => ['c-bag', 95, 79, 'piece', 'Structured bag with a gold clasp.'],
                'Printed Heels' => ['c-heels', 58, 0, 'pair', 'Block print fabric, 8 cm heel.'],
            ]],
            'Men' => ['c-jacket2', [
                'Bomber Jacket' => ['c-jacket2', 64, 52, 'piece', 'Light, wind-proof and easy to pack.'],
                'Grey Hoodie' => ['c-hoodie', 36, 0, 'piece', 'Brushed fleece with a deep hood.'],
                'Dark Denim Jeans' => ['c-jeans2', 38, 0, 'piece', 'Straight leg, washed once for a deep blue.'],
                'Leather Wallet' => ['c-wallet', 22, 17, 'piece', 'Six cards, two note pockets.'],
            ]],
            'Shoes' => ['c-sneak2', [
                'Tan Street Sneakers' => ['c-sneak2', 68, 0, 'pair', 'Suede upper with a gum sole.'],
                'Retro Runners' => ['c-sneak3', 72, 59, 'pair', 'Air cushion heel and breathable mesh.'],
                'Pastel Sneakers' => ['c-sneak4', 66, 0, 'pair', 'Soft colours and a platform sole.'],
                'Cork Sandals' => ['c-sandals', 29, 0, 'pair', 'Footbed that takes the shape of your foot.'],
            ]],
            'Accessories' => ['c-sung', [
                'Black Sunglasses' => ['c-sung', 25, 0, 'piece', 'UV400 lenses in a classic frame.'],
                'Round Gold Sunglasses' => ['c-sung2', 27, 21, 'piece', 'Thin metal frame, green lenses.'],
                'Minimal Wrist Watch' => ['c-watch2', 55, 0, 'piece', 'Leather strap and a white dial.'],
                'White Cap' => ['c-cap', 11, 0, 'piece', 'One size, adjustable at the back.'],
                'Silver Necklace Set' => ['c-necklace', 33, 26, 'set', 'Handmade, with matching earrings.'],
            ]],
        ]],
        ['Gadget World', 'c-headph', 'c-camera', 'Hafeez Centre, Gulberg, Lahore', 'Phones, cameras and gaming with one year of warranty.', [
            'Phones and tablets' => ['c-phone', [
                'Smartphone 128 GB' => ['c-phone', 389, 349, '6.1 inch', 'Dual camera, face unlock and fast charging.'],
                'Smartphone Pro 256 GB' => ['c-phone2', 520, 0, '6.7 inch', 'Large bright display and a three-lens camera.'],
                'Tablet 11 inch' => ['c-tablet', 330, 299, '128 GB', 'For films, drawing and study, with pen support.'],
            ]],
            'Computers' => ['c-laptop2', [
                'Laptop 13 inch' => ['c-laptop2', 990, 920, '16 GB, 1 TB', 'Fast, silent and only 1.3 kg.'],
                'Desktop 24 inch' => ['c-monitor', 780, 0, 'all in one', 'Slim screen with the computer inside.'],
                'Wireless Keyboard' => ['c-keyb', 39, 0, 'piece', 'Low, quiet keys. Pairs with three devices.'],
                'Optical Mouse' => ['c-mouse', 15, 12, 'piece', 'Fits either hand, 18 months on one battery.'],
            ]],
            'Sound and vision' => ['c-headph', [
                'Studio Headphones' => ['c-headph', 79, 65, 'piece', 'Soft ear pads and 40 hours of play time.'],
                'Portable Speaker' => ['c-speaker', 34, 0, 'piece', 'Waterproof, with deep bass for its size.'],
                'Mirrorless Camera' => ['c-camera', 610, 560, 'with lens', '24 megapixels and 4K video.'],
                'Instant Camera' => ['c-camera2', 85, 0, 'piece', 'Your photo in your hand in one minute.'],
                'Camera Drone' => ['c-drone', 275, 0, 'piece', 'Stable flight, 30 minutes and 4K video.'],
                'Game Controller' => ['c-pad', 49, 42, 'piece', 'Wireless, with vibration and a headset port.'],
            ]],
        ]],
        ['Home & Living', 't-sofa2', 'h-9', 'Main Boulevard, Johar Town, Lahore', 'Furniture, kitchen and small things that make a home.', [
            'Furniture' => ['t-sofa', [
                'Green Velvet Sofa' => ['t-sofa', 480, 429, '3 seats', 'Deep seats, wooden legs and a washable cover.'],
                'White Armchair' => ['t-chair2', 165, 0, 'piece', 'Button back and a solid frame.'],
                'Round Dining Table' => ['t-table', 140, 119, '80 cm', 'Seats three. Chairs are sold separately.'],
                'Oak Wardrobe' => ['t-ward', 310, 0, '2 doors', 'Hanging rail, shelf and one drawer.'],
                'Work Desk' => ['t-desk', 185, 0, '140 cm', 'Room for a screen, papers and coffee.'],
            ]],
            'Kitchen' => ['c-pots', [
                'Cast Iron Pots' => ['c-pots', 62, 54, 'set of 2', 'Keeps the heat; for stove and oven.'],
                'Cooking Utensils' => ['c-utensils', 18, 0, '6 pieces', 'Ladle, turner, spoon and more, with a hook.'],
                'White Coffee Mug' => ['c-mug', 6, 0, '350 ml', 'Thick porcelain that keeps your coffee warm.'],
                'Retro Fridge' => ['t-fridge', 540, 489, '280 litres', 'Mint green, low energy, with a freezer box.'],
                'Washing Machine' => ['t-wash', 395, 0, '8 kg', '15 programmes and a quiet motor.'],
            ]],
            'Decoration' => ['c-vase', [
                'Desk Lamp, Black' => ['t-lamp', 26, 0, 'piece', 'Turns in every direction, warm light.'],
                'Clay Ring Vase' => ['c-vase', 21, 16, '22 cm', 'Hand-formed; for one or two dry stems.'],
                'Floral Cushions' => ['c-pillow', 17, 0, 'pair', 'Cotton covers with a zip.'],
                'Lighted Mirror' => ['c-mirror', 88, 75, '60 x 90 cm', 'Even light around the edge, touch switch.'],
                'Indoor Plant' => ['c-plant', 13, 0, 'with pot', 'Easy to keep. Water once a week.'],
                'Woven Rug' => ['t-rug', 98, 0, '160 x 230 cm', 'Short pile, soft and hard-wearing.'],
            ]],
        ]],
        ['Glow Beauty', 'c-makeup', 'c-skin', 'Packages Mall, Lahore', 'Make-up, skin care and perfume.', [
            'Make-up' => ['c-makeup', [
                'Everyday Make-up Set' => ['c-makeup', 42, 34, '10 pieces', 'Brushes, blush, mascara and two lip colours.'],
                'Rose Perfume' => ['c-perf2', 58, 49, '50 ml', 'Rose, vanilla and a little cedar wood.'],
                'Red Glass Bangles' => ['c-bangles', 5, 0, '12 pieces', 'Hand-made glass bangles in deep red.'],
            ]],
            'Skin care' => ['c-cream', [
                'Day Cream' => ['c-cream', 16, 0, '50 ml', 'Light cream with sun protection SPF 30.'],
                'Gentle Face Wash' => ['c-serum', 9, 7.5, '100 ml', 'Cleans without drying your skin.'],
                'Three Step Skin Set' => ['c-skin', 45, 38, '3 tubes', 'Cleanser, treatment and moisturiser.'],
            ]],
            'Flowers and gifts' => ['c-roses', [
                'Two Dozen Red Roses' => ['c-roses', 28, 0, 'bunch', 'Cut in the morning, delivered the same day.'],
                'White Lilies' => ['c-lilies', 24, 19, 'bunch', 'Fresh lilies with a strong, sweet scent.'],
                'Gold Earrings' => ['c-earrings', 145, 0, 'pair', 'Gold plated, in a gift box.'],
                'Diamond-cut Ring' => ['c-ring', 210, 185, 'piece', 'Bright stones on a fine band.'],
            ]],
        ]],
        ['Play & Learn', 'c-toys', 'c-teddy', 'Bahria Town, Lahore', 'Toys, sport and stationery for every age.', [
            'Toys' => ['c-toys', [
                'Wooden Train Set' => ['c-toys', 32, 27, '40 pieces', 'Track, bridge and three trains.'],
                'Brown Teddy Bear' => ['c-teddy', 14, 0, '45 cm', 'Soft and washable.'],
                'Baby Panda Plush' => ['c-panda', 12, 0, '30 cm', 'A quiet friend for small hands.'],
                'Building Bricks' => ['s-kids', 26, 22, '500 pieces', 'Many colours; fits the common brands.'],
            ]],
            'Sport' => ['c-foot', [
                'Match Football' => ['c-foot', 19, 0, 'size 5', 'Stitched panels, holds its air.'],
                'Basketball' => ['c-basket', 21, 0, 'size 7', 'Good grip for indoors and outdoors.'],
                'White Cricket Ball' => ['c-cricketball', 8, 6.5, 'piece', 'Leather, four-piece, for evening matches.'],
            ]],
            'Music and paper' => ['c-guitar', [
                'Acoustic Guitar' => ['c-guitar', 95, 82, 'full size', 'Spruce top with a warm sound, bag included.'],
                'Sketch Book and Pencils' => ['c-notebook', 9, 0, 'set', '100 thick pages and two soft pencils.'],
                'Story Books' => ['c-books', 18, 0, 'set of 4', 'For readers from 9 to 12.'],
                'Steel Water Bottle' => ['c-bottle', 13, 0, '600 ml', 'Keeps drinks cold for 24 hours.'],
            ]],
        ]],
    ],
    'grocery' => [
        [null, '', '', '', 'A full basket of fresh food, brought to your kitchen.', [
            'Fruit and vegetables' => ['cat-fruit', [
                'Strawberries' => ['g-strawberry', 3.4, 2.9, '500 g', 'Sweet and firm, from this week.'],
                'Oranges' => ['g-orange', 2.2, 0, '1 kg', 'Juicy and easy to peel.'],
                'Black Grapes' => ['g-grapes', 3.1, 0, '500 g', 'Seedless, chilled.'],
                'Carrots' => ['g-carrot', 1.1, 0, '1 kg', 'Crunchy, with the green still on.'],
                'Red Onions' => ['g-onion', 0.9, 0, '1 kg', 'Dry and strong in taste.'],
                'Cucumbers' => ['g-cucum', 1, 0, '1 kg', 'For salad and raita.'],
                'Garlic' => ['g-garlic', 1.3, 0, '250 g', 'Whole bulbs.'],
            ]],
            'Dairy and basics' => ['cat-dairy', [
                'Fresh Milk' => ['g-milk', 1.4, 0, '1 litre', 'Full cream, pasteurised.'],
                'Salted Butter' => ['g-butter', 2.6, 0, '250 g', 'For bread and for baking.'],
                'Farm Cheese' => ['g-cheese', 5.4, 4.6, '400 g', 'Aged for three months.'],
                'Strawberry Yogurt' => ['g-yog', 2.8, 0, '4 cups', 'With pieces of real fruit.'],
            ]],
        ]],
        ['Fresh Valley Market', 'g-pepper', 'cat-fruit', 'Township, Lahore', 'Fruit and vegetables straight from the growers.', [
            'Fruit' => ['g-pineapple', [
                'Watermelon' => ['g-watermelon', 3.2, 2.7, 'piece, 4 kg', 'Red, sweet and cold.'],
                'Pineapple' => ['g-pineapple', 2.9, 0, 'piece', 'Ripe and ready to cut.'],
                'Pomegranates' => ['g-pomegranate', 4.1, 0, '1 kg', 'Dark red seeds, very juicy.'],
                'Peaches' => ['g-peach', 3.3, 0, '1 kg', 'Soft, sweet and fragrant.'],
                'Lemons' => ['g-lemon', 1.6, 0, '500 g', 'Thin skin, lots of juice.'],
                'Fresh Dates' => ['g-dates', 4.5, 3.9, '1 kg', 'Red dates from the south.'],
            ]],
            'Vegetables' => ['g-broccoli', [
                'Red Bell Peppers' => ['g-pepper', 2.4, 0, '500 g', 'Sweet and thick.'],
                'Broccoli' => ['g-broccoli', 1.9, 0, 'piece', 'Tight, dark green heads.'],
                'Green Chillies' => ['g-chilli', 0.7, 0, '250 g', 'Hot. A few go a long way.'],
                'Sweet Corn' => ['g-corn', 1.8, 1.5, '4 cobs', 'Boil for eight minutes, add butter.'],
                'White Cabbage' => ['g-cabbage', 1.2, 0, 'piece', 'For salad and stir-fry.'],
                'Ginger' => ['g-ginger', 1.1, 0, '250 g', 'Fresh root for tea and curry.'],
            ]],
        ]],
        ['Pantry Plus', 'g-spice', 'g-lentils', 'Wapda Town, Lahore', 'Rice, spices, snacks and everything that fills a cupboard.', [
            'Cooking' => ['g-spice', [
                'Whole Spice Box' => ['g-spice', 6.5, 5.5, '9 spices', 'Cumin, cloves, cardamom, chilli and more.'],
                'Mixed Lentils' => ['g-lentils', 5.2, 0, '7 kinds, 2 kg', 'Cleaned and sorted.'],
                'Olive Oil' => ['g-oil', 8.9, 7.9, '750 ml', 'Extra virgin, first cold press.'],
                'Italian Pasta' => ['g-pasta', 2.1, 0, '500 g', 'Durum wheat, cooks in 10 minutes.'],
                'Whole Wheat' => ['g-flour', 4.4, 0, '5 kg', 'For home milling or slow cooking.'],
            ]],
            'Snacks and breakfast' => ['g-cereal', [
                'Corn Flakes' => ['g-cereal', 3.6, 0, '500 g', 'Crisp, low in sugar.'],
                'Almonds' => ['g-nuts', 7.8, 6.9, '500 g', 'Raw, large size.'],
                'Dark Chocolate' => ['g-choc', 3.9, 0, '200 g', '70% cocoa, for eating and baking.'],
                'Party Crisps' => ['g-chips', 4.2, 0, '10 bags', 'Mixed flavours.'],
            ]],
            'Tea and coffee' => ['g-tea', [
                'Green Tea' => ['g-tea', 3.7, 0, '100 g', 'Loose leaves, light and fresh.'],
                'Coffee Beans' => ['g-beans', 9.5, 8.2, '500 g', 'Medium roast with a chocolate note.'],
            ]],
        ]],
        ['Meat & Fish Corner', 'g-meat', 'g-rawfish', 'Allama Iqbal Town, Lahore', 'Halal meat and fresh fish, cut the way you like.', [
            'Meat' => ['g-meat', [
                'Beef Cuts' => ['g-meat', 11.5, 0, '1 kg', 'Halal, trimmed and packed cold.'],
                'Chicken Breast' => ['g-chick', 6.2, 5.6, '1 kg', 'Boneless, never frozen.'],
            ]],
            'Fish' => ['g-rawfish', [
                'River Fish' => ['g-rawfish', 8.4, 0, '1 kg', 'Caught at night, cleaned on request.'],
            ]],
        ]],
    ],
    'pharmacy' => [
        [null, '', '', '', 'Medicine and care with a pharmacist you can ask.', [
            'Medicine' => ['cat-medicine', [
                'Cold and Flu Capsules' => ['m-pills2', 4.2, 0, '20 capsules', 'Eases a blocked nose and headache. Read the leaflet first.'],
                'Pain Relief Tablets' => ['m-pills', 2.6, 2.2, '24 tablets', 'For headache and fever. Not on an empty stomach.'],
            ]],
            'Personal care' => ['cat-care', [
                'Bamboo Toothbrushes' => ['m-tooth', 5.5, 0, '3 pieces', 'Soft bristles, handle made of bamboo.'],
                'Hand Sanitizer Spray' => ['m-sanitizer', 3.1, 2.6, '200 ml', '70% alcohol with aloe.'],
            ]],
        ]],
        ['City Medicos', 'm-pharm', 'm-pharm', 'Jail Road, Lahore', 'Open every day until midnight, with home delivery.', [
            'Vitamins' => ['m-pills3', [
                'Multivitamin' => ['m-pills3', 8.9, 7.5, '60 tablets', 'One a day with food.'],
                'Zinc and Vitamin C' => ['m-pills5', 6.4, 0, '30 tablets', 'Orange flavour, dissolves in water.'],
                'Omega 3' => ['m-therm', 11.2, 0, '60 capsules', 'Fish oil for heart and joints.'],
            ]],
            'First aid' => ['m-firstaid', [
                'Family First Aid Box' => ['m-firstaid', 16.5, 13.9, '60 pieces', 'Bandages, tape, scissors and antiseptic.'],
                'Surgical Masks' => ['m-mask', 4.8, 0, '50 pieces', 'Three layers, soft ear loops.'],
            ]],
            'Mother and baby' => ['m-baby', [
                'Baby Play Set' => ['m-baby', 21, 0, 'set', 'Soft animals and wooden shapes, from 6 months.'],
                'Baby Lotion' => ['c-serum', 5.9, 0, '200 ml', 'Without perfume, for sensitive skin.'],
            ]],
        ]],
        ['Wellness Pharmacy', 'c-skin', 'c-cream', 'Y Block, DHA, Lahore', 'Skin care, fitness and natural health.', [
            'Skin' => ['c-cream', [
                'Repair Cream' => ['c-cream', 12.5, 0, '60 ml', 'For dry and itchy skin.'],
                'Skin Treatment Kit' => ['c-skin', 39, 33, '3 tubes', 'Eight weeks of care for problem skin.'],
            ]],
            'Healthy living' => ['g-tea', [
                'Herbal Tea' => ['g-tea', 4.3, 0, '25 bags', 'Camomile, mint and ginger.'],
                'Raw Almonds' => ['g-nuts', 6.8, 0, '400 g', 'A handful a day.'],
                'Granola, no sugar' => ['x-granola', 5.6, 4.9, '400 g', 'Oats, seeds and coconut.'],
            ]],
        ]],
    ],
    'booking' => [
        [null, '', '', '', 'Quiet rooms around a green garden, close to the city centre.', [
            'Rooms' => ['cat-rooms', [
                'Twin Room' => ['b-room2', 42, 36, 'day', 'Two single beds, desk and garden view.'],
                'Deluxe Suite' => ['b-suite', 110, 0, 'day', 'Bedroom, sitting room and breakfast for two.'],
            ]],
            'Halls' => ['cat-halls', [
                'Conference Room' => ['b-conf', 120, 99, 'day', 'For 40 people, with a screen and tea breaks.'],
                'Wedding Hall' => ['b-wedding', 480, 0, 'day', 'Stage, flowers and seats for 300 guests.'],
            ]],
        ]],
        ['Ocean Pearl Resort', 'b-2', 'b-6', 'Clifton, Karachi', 'Pool, palm trees and the sea in front of your door.', [
            'Rooms' => ['cat-rooms', [
                'Pool View Room' => ['b-pool', 85, 72, 'day', 'Balcony over the pool, breakfast included.'],
                'Beach Bungalow' => ['b-beach', 130, 0, 'day', 'Ten steps from the sand, for up to four people.'],
                'Family Villa' => ['b-1', 210, 185, 'day', 'Three bedrooms, terrace and a private pool.'],
            ]],
        ]],
        ['Mountain Escape', 'b-cabin', 'v-snow', 'Nathia Gali, Abbottabad', 'Wooden cabins and tents between pine trees.', [
            'Nature stays' => ['b-cabin', [
                'Wooden Cabin' => ['b-cabin', 65, 55, 'day', 'Fireplace, small kitchen and mountain air.'],
                'Lakeside Tent' => ['b-tent', 24, 0, 'day', 'Real beds inside, campfire outside.'],
                'Hillside Lodge' => ['b-5', 95, 0, 'day', 'Wide view and a hot dinner every evening.'],
            ]],
        ]],
        ['Grand City Hotel', 'b-lobby', 'b-lobby', 'Blue Area, Islamabad', 'Business hotel with meeting rooms and a restaurant.', [
            'Rooms' => ['cat-rooms', [
                'Business Room' => ['b-room', 68, 59, 'day', 'Large desk, fast Wi-Fi and late check-out.'],
                'Classic Sitting Suite' => ['b-4', 125, 0, 'day', 'Sofa corner, bathtub and city view.'],
            ]],
            'Halls' => ['cat-halls', [
                'Lecture Hall' => ['b-hall', 190, 160, 'day', '120 seats, sound system and projector.'],
                'Restaurant Table' => ['b-table', 15, 0, 'fixed', 'Table for four, the amount comes off your bill.'],
            ]],
        ]],
    ],
    'service' => [
        [null, '', '', '', 'Trained people for cleaning, repairs and beauty, at your door.', [
            'Cleaning' => ['cat-cleaning', [
                'Window Cleaning' => ['s-clean', 9, 0, 'hour', 'Inside and outside, up to the second floor.'],
                'Carpet Cleaning' => ['s-clean2', 14, 11, 'fixed', 'One room, machine cleaned and dried.'],
                'Laundry and Folding' => ['s-laun', 6, 0, 'fixed', 'Up to 6 kg, back the next day.'],
            ]],
            'Repairs' => ['cat-repair', [
                'Wall Painting' => ['s-paint', 40, 34, 'day', 'One room, two coats, floor covered.'],
                'Drill and Fix' => ['s-wood', 8, 0, 'hour', 'Shelves, curtain rails, lamps and pictures.'],
                'Pipe Repair' => ['s-plumb', 13, 0, 'hour', 'Leaks, valves and water pressure.'],
            ]],
            'Beauty' => ['cat-beauty', [
                'Manicure at Home' => ['s-nails', 11, 9, 'fixed', 'Shape, care and colour.'],
                'Back Massage' => ['s-mass', 18, 0, 'hour', 'A relaxing hour by a trained therapist.'],
            ]],
        ]],
        ['AutoCare Pro', 's-mech', 's-carwash', 'Ferozepur Road, Lahore', 'Car wash and repairs, in the workshop or in your drive.', [
            'Car wash' => ['s-carwash', [
                'Foam Wash' => ['s-carwash', 7, 5.5, 'fixed', 'Outside wash with foam and hand drying.'],
                'Full Detailing' => ['s-carwash2', 45, 39, 'fixed', 'Polish, wax, seats and carpets.'],
            ]],
            'Car repair' => ['s-mech', [
                'Engine Check' => ['s-mech', 20, 0, 'fixed', 'Computer test, belts, fluids and a written report.'],
                'Oil and Filter Change' => ['s-mech2', 25, 21, 'fixed', 'Includes 4 litres of synthetic oil.'],
            ]],
        ]],
        ['Gentlemen Barbers', 's-barb2', 's-barb2', 'Phase 6, DHA, Lahore', 'Classic cuts, hot towel shave and good conversation.', [
            'Barber' => ['s-barb2', [
                'Hot Towel Shave' => ['s-barb', 8, 0, 'fixed', 'Straight razor, hot towel and balm.'],
                'Cut and Beard' => ['s-barbertools', 12, 10, 'fixed', 'Hair cut, beard trim and styling.'],
                'Head Massage' => ['s-mass2', 9, 0, 'fixed', '30 minutes with warm oil.'],
            ]],
        ]],
        ['Expert Hub', 's-photo', 'j-7', 'Garden Town, Lahore', 'Teachers, chefs, photographers and computer help by the hour.', [
            'Lessons' => ['s-tutor2', [
                'Home Tutor' => ['s-tutor2', 10, 8, 'hour', 'Maths and science for grades 5 to 10.'],
                'Exam Preparation' => ['s-tutor', 14, 0, 'hour', 'Study plan, past papers and feedback.'],
            ]],
            'Events' => ['s-photo', [
                'Event Photographer' => ['s-photo', 35, 29, 'hour', 'Edited photos within three days.'],
                'Private Chef' => ['s-chef', 60, 0, 'day', 'Menu, shopping, cooking and cleaning up.'],
                'Cooking Class' => ['s-chef2', 22, 0, 'fixed', 'Two hours, three dishes, for two people.'],
            ]],
            'Technology and pets' => ['s-computer', [
                'Computer Repair' => ['s-computer', 16, 0, 'fixed', 'Diagnosis, cleaning and new parts if you agree.'],
                'Dog Grooming' => ['s-pet', 17, 14, 'fixed', 'Bath, brush and nail trim at home.'],
                'Garden Care' => ['s-garden', 12, 0, 'hour', 'Planting, cutting and watering plan.'],
            ]],
        ]],
    ],
];
