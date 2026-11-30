-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Mar 16, 2026 at 03:45 AM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `miniamazon`
--

-- --------------------------------------------------------

--
-- Table structure for table `admin_users`
--

CREATE TABLE `admin_users` (
  `id` int(11) NOT NULL,
  `username` varchar(80) NOT NULL,
  `password` varchar(255) NOT NULL,
  `created_at` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `admin_users`
--

INSERT INTO `admin_users` (`id`, `username`, `password`, `created_at`) VALUES
(1, 'vibhuti rajput', 'scrypt:32768:8:1$yHG3RQLMjXt73sOs$b1167cbc621a8847732c964bade5333bf5df5134713f6256ebe9334bcf3e30136e9344be88f3bbd053b986f69107a2928d1dd4e2a16e02e6a1603672204e1868', '2026-03-10 10:40:18');

-- --------------------------------------------------------

--
-- Table structure for table `cart_items`
--

CREATE TABLE `cart_items` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `quantity` int(11) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `categories`
--

CREATE TABLE `categories` (
  `id` int(11) NOT NULL,
  `name` varchar(80) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `categories`
--

INSERT INTO `categories` (`id`, `name`) VALUES
(4, 'Beauty'),
(6, 'Books'),
(1, 'Electronics'),
(2, 'Fashion'),
(8, 'Grocery'),
(3, 'Home & Living'),
(5, 'Sports'),
(7, 'Toys & Kids');

-- --------------------------------------------------------

--
-- Table structure for table `orders`
--

CREATE TABLE `orders` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `total_amount` decimal(10,2) NOT NULL DEFAULT 0.00,
  `status` enum('Pending','Processing','Shipped','Delivered','Cancelled') DEFAULT 'Pending',
  `shipping_address` text DEFAULT NULL,
  `order_date` datetime DEFAULT current_timestamp(),
  `payment_method` varchar(50) DEFAULT 'cod'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `orders`
--

INSERT INTO `orders` (`id`, `user_id`, `total_amount`, `status`, `shipping_address`, `order_date`, `payment_method`) VALUES
(1, 1, 1539.26, 'Delivered', 'vibhuti chauhan, Dhebarbhai road, Rajkot, Gujarat - 360002, Ph: 1234567890', '2026-03-10 22:35:01', 'cod'),
(2, 2, 1026.06, 'Shipped', 'pooja Kava, Om nagar, Rajkot, Gujarat - 360004, Ph: 6354246899', '2026-03-11 13:32:19', 'cod'),
(3, 2, 855.05, 'Delivered', 'pooja kava, mavdi, Rajkot, Gujarat - 360002, Ph: 1234567890', '2026-03-11 14:29:26', 'cod'),
(4, 1, 310.00, 'Pending', 'vibhuti chauhan, Dhebarbhai road, Rajkot, Gujarat - 360002, Ph: 1234567890', '2026-03-13 11:18:07', 'cod'),
(5, 1, 735.14, 'Cancelled', 'khyati chauhan, mavdi, Rajkot, Gujarat - 360004, Ph: 5648921357', '2026-03-13 17:30:17', 'cod'),
(6, 1, 1632.08, 'Pending', 'khyati chauhan, mavdi, Rajkot, Gujarat - 360004, Ph: 6398542651', '2026-03-14 23:43:20', 'cod');

-- --------------------------------------------------------

--
-- Table structure for table `order_items`
--

CREATE TABLE `order_items` (
  `id` int(11) NOT NULL,
  `order_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `quantity` int(11) NOT NULL DEFAULT 1,
  `price` decimal(10,2) NOT NULL,
  `discount` decimal(5,2) DEFAULT 0.00,
  `subtotal` decimal(10,2) DEFAULT 0.00
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `order_items`
--

INSERT INTO `order_items` (`id`, `order_id`, `product_id`, `quantity`, `price`, `discount`, `subtotal`) VALUES
(1, 1, 18, 1, 555.15, 4.00, 532.94),
(2, 1, 15, 2, 599.00, 16.00, 1006.32),
(3, 2, 24, 1, 1140.07, 10.00, 1026.06),
(4, 3, 17, 1, 900.05, 5.00, 855.05),
(5, 4, 48, 1, 300.00, 13.00, 261.00),
(6, 5, 40, 1, 799.06, 8.00, 735.14),
(7, 6, 41, 2, 850.04, 4.00, 1632.08);

-- --------------------------------------------------------

--
-- Table structure for table `products`
--

CREATE TABLE `products` (
  `id` int(11) NOT NULL,
  `name` varchar(200) NOT NULL,
  `category` int(11) DEFAULT NULL,
  `subcategory` int(11) DEFAULT NULL,
  `price` decimal(10,2) NOT NULL DEFAULT 0.00,
  `discount` int(11) DEFAULT 0,
  `description` text DEFAULT NULL,
  `image_url` varchar(300) DEFAULT NULL,
  `created_at` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `products`
--

INSERT INTO `products` (`id`, `name`, `category`, `subcategory`, `price`, `discount`, `description`, `image_url`, `created_at`) VALUES
(2, 'Vivo V30 5G Smartphone', 1, NULL, 45000.01, 1, 'Processor - Dimensity 920\r\nDisplay - 6.44″ (16.36 cm) 90Hz AMOLED\r\nRear Camera - 64+8+2 MP\r\nFront Camera - 32 MP\r\nRAM | Storage - 8 GB Ram | 128 GB Storage\r\nBattery - 4500 mAh | 44W Fast Charging', 'https://i.pinimg.com/736x/53/9a/f5/539af593f01b41f6bdaa80ab15c1b0e1.jpg', '2026-03-10 11:03:14'),
(3, 'motorola edge 50 ultra', 1, NULL, 42000.03, 2, 'Chipset: Snapdragon 8s Gen 3\r\nRAM: 12GB/16GB\r\nPenyimpanan: Hingga 1TB\r\nKamera Belakang:\r\n50MP utama (f/1.6) dengan OIS\r\n64MP telefoto (f/2.4) dengan zoom optik 3x\r\n50MP ultrawide (f/2.0) dengan bidang pandang 122°\r\nKamera Depan: 50MP (f/1.9)\r\nBaterai: 4500mAh', 'https://i.pinimg.com/736x/0c/cf/bd/0ccfbdc841615c751eb6e7f0da574a33.jpg', '2026-03-10 16:39:16'),
(4, 'iPhone 17 Pro Max Orange', 1, NULL, 130000.01, 1, 'Discover the sleek iPhone 17 Pro Max in bold orange. Featuring a powerful triple-camera system, premium Apple design, and next-gen performance for 2025.', 'https://i.pinimg.com/736x/9a/cd/80/9acd80fde83863f692d3349470013137.jpg', '2026-03-10 16:49:26'),
(5, 'OnePlus 12R', 1, NULL, 35500.05, 1, 'Fast & Smooth for years: Snapdragon 8 Gen 2 Mobile Platform, Up to 16GB of LPDDR5X RAM with RAM-Vita - Dual Cryo-velocity VC Cooling System, TÜV SÜD 48-Month Fluency Rating Display with Dolby Vision, and a DisplayMate A+ rating.', 'https://i.pinimg.com/736x/31/8a/af/318aaf62840e047a98a63ba82d9e8eed.jpg', '2026-03-10 16:56:11'),
(6, 'Samsung galaxy S25 Ultra', 1, NULL, 129999.05, 1, 'Circle it, find it. Hear it, find it Circle to Search with Google allows you to search anything on your screen and get information faster with AI Overviews', 'https://i.pinimg.com/736x/d8/e6/9f/d8e69f9b36b7a2cf0a3add6d0d83498a.jpg', '2026-03-10 17:00:34'),
(7, 'Oppo Find X9 Pro 5G', 1, NULL, 85770.01, 5, 'Oppo Find X9 Pro 5G (Titanium Charcoal, 16GB RAM, 512GB Storage)', 'https://i.pinimg.com/736x/9b/95/5a/9b955a65b255df45f2a86035ceffb4f0.jpg', '2026-03-10 17:06:15'),
(8, 'Realme 16 Pro5G', 1, NULL, 50000.01, 4, 'Realme 16 Pro 5g (lila, 256gb 12gb Ram) Dimensity 7300 Max Global Version.', 'https://i.pinimg.com/736x/74/34/62/743462301381c12b156e049326fc371e.jpg', '2026-03-10 17:09:15'),
(9, 'Google Pixel 10 Pro XL', 1, NULL, 120999.03, 6, 'Google Pixel 10 Pro XL is the ultimate Pixel experience, featuring advanced AI - Gemini, unbelievable camera quality, impeccable design, and the next-gen Google Tensor G5 chip[1]', 'https://i.pinimg.com/1200x/99/04/70/99047043569009060b2b7537422d7f33.jpg', '2026-03-10 17:14:28'),
(10, 'Black gold luxury face cream', 4, NULL, 1500.01, 1, 'Black gold luxury packaging for a face cream', 'https://i.pinimg.com/736x/7d/c4/21/7dc4210666fef449c7a46be73b2c6092.jpg', '2026-03-10 17:19:29'),
(11, 'Top-Rated Skincare Products', 4, NULL, 5000.05, 10, 'Looking for skincare that truly delivers results? 🌿\r\nExplore the most trusted USA skincare products loved by dermatologists and beauty experts. From acne solutions to brightening serums — everything your skin needs is here in one place.', 'https://i.pinimg.com/736x/a1/51/b3/a151b351f59a0f322d1676bde4804eba.jpg', '2026-03-10 17:22:12'),
(12, 'Makeup Kit', 4, NULL, 3000.06, 5, 'An innovative loose powder that sets your makeup, leaving the most natural and soft-focus finish.', 'https://i.pinimg.com/1200x/e6/1a/48/e61a48109a5139ffb9b4c5bc7c01bb9b.jpg', '2026-03-10 17:25:33'),
(13, 'Vitamin C Serum', 4, NULL, 500.03, 5, 'Vitamin C Serum is ligthweigth,liquid,skincare product that contains vitamin C.', 'https://i.pinimg.com/1200x/3d/09/61/3d09615b7d1c2da12102a42861e8276a.jpg', '2026-03-10 17:31:18'),
(14, 'Charlotte Tilbury Pillow Talk Lip Kit', 4, NULL, 5000.05, 5, 'This is a luxury lip makeup set from the brand Charlotte Tilbury. The Pillow Talk Lip Kit usually includes two main products designed to create a soft pink-nude lip look.', 'https://i.pinimg.com/736x/71/73/3f/71733f7e08c37317bb633e10fc64fb37.jpg', '2026-03-10 17:41:22'),
(15, 'Bella Vita Luxury – Date Woman Parfum', 4, NULL, 599.00, 16, 'Date Woman by Bella Vita Luxury is fruity-floral perfume designed for women. It has a sweet and elegant fragrance that feels feminine, modern, and perfect for special occasions.', 'https://i.pinimg.com/736x/40/df/3f/40df3f7558928dcd95f0834ec780daa4.jpg', '2026-03-10 17:47:53'),
(16, 'Best eyeshadow palette', 4, NULL, 3500.11, 3, 'Best eyeshadow palettes for brown eye eyed girls sombras para ojos cafes obscuro negro maquillaje makeup noirette diary beauty blogger de belleza mexicana.', 'https://i.pinimg.com/1200x/d7/35/58/d73558a616e7a04278bd91de79c2d958.jpg', '2026-03-10 17:54:20'),
(17, 'Lakeme 9 to 5 primmer', 4, NULL, 900.05, 5, 'Lakme 9to5 Primer + Matte Perfect Cover Foundation is a liquid face foundation with a built-in primer that helps create smooth, even, and matte-finish skin.', 'https://i.pinimg.com/1200x/5b/59/d3/5b59d3bf03cd899a5ffbfca91259d64f.jpg', '2026-03-10 17:59:09'),
(18, 'Power Within', 6, NULL, 555.15, 4, 'Lakme 9To5 Powerplay (Power Within) Priming Foundation is a liquid foundation that combines a primer and foundation in one product to give smooth, flawless skin', 'https://i.pinimg.com/736x/08/1d/72/081d721b55022797a6544fbdd844bdbf.jpg', '2026-03-10 18:04:45'),
(19, 'Bhagavat Gita', 6, NULL, 400.02, 4, 'The Bhagavad Gita is a 700-verse Hindu scripture containing the divine conversation between Lord Krishna and Arjuna on the battlefield of Kurukshetra, offering timeless wisdom on duty, devotion, and the path to inner peace.', 'https://i.pinimg.com/736x/b2/0b/a9/b20ba90263dc05997b8b86d040be06b9.jpg', '2026-03-11 10:57:26'),
(20, 'The Void', 6, NULL, 395.05, 5, 'Eye-catching, genre-perfect book cover designs built to grab attention in crowded markets. Ideal for indie authors, self-publishers and digital creators looking for premium, professional covers that elevate their brand and drive sales. Designs that speak directly to your readers and tell your story visually.', 'https://i.pinimg.com/736x/96/c3/98/96c3980f6c14c046ad3f231dc15efd3d.jpg', '2026-03-11 11:01:14'),
(21, 'The Blind Justice Book Cover', 6, NULL, 525.03, 5, 'book cover desgin by sesper_7t.', 'https://i.pinimg.com/736x/bb/2e/27/bb2e277bb2a26a5f0f75a41582006e0c.jpg', '2026-03-11 11:04:23'),
(22, 'REGEN JACKET', 2, NULL, 3500.07, 2, 'A high-performance jacket engineered for all-weather protection, combining lightweight durability with superior insulation to keep you warm, dry, and unstoppable in any condition.', 'https://i.pinimg.com/736x/19/86/dd/1986dd830d7380ee39a053571f80e4a9.jpg', '2026-03-11 11:08:49'),
(23, 'Linene Outfit', 2, NULL, 6730.02, 7, 'easy breezy linen all the way.', 'https://i.pinimg.com/1200x/35/2b/c6/352bc6392f577951a691e59a039f56dd.jpg', '2026-03-11 11:14:21'),
(24, 'Styledose Rose Gold Luna Link Watch', 2, NULL, 1140.07, 10, 'Elevate your wrist game with this stunning rose gold timepiece. Featuring a minimalist dual-tone dial and unique circular link detailing, it’s where high-fashion jewelry meets functional precision', 'https://i.pinimg.com/736x/56/d2/5a/56d25a9f8831f2cf454a68c8521d6fd5.jpg', '2026-03-11 11:18:49'),
(25, 'Luxury Designer Belts Edit', 2, NULL, 800.09, 8, 'conic buckles. Precision leather. Statement elegance.', 'https://i.pinimg.com/736x/d5/89/c6/d589c6e362759616a3ec7263e04dbda3.jpg', '2026-03-11 11:21:56'),
(26, 'Mini Basket', 8, NULL, 750.04, 2, 'Grocery basket and list of products,basket,budget.', 'https://i.pinimg.com/1200x/66/5b/01/665b0171f3c3a303cd1ac3413e9b3215.jpg', '2026-03-11 11:26:32'),
(27, 'Moringa Powder', 8, NULL, 325.09, 4, 'Pure Moringa Powder, packed with essential vitamins, minerals, and antioxidants, delivering a powerful natural boost to your energy, immunity, and overall wellness every day.', 'https://i.pinimg.com/736x/49/c7/51/49c7516f6dbffe2a074c33e719a81dc8.jpg', '2026-03-11 11:28:40'),
(28, 'super Oats', 8, NULL, 200.04, 6, 'oats is the best thing that increase the health and imune for the gym people.', 'https://i.pinimg.com/736x/4a/0f/10/4a0f10e475747a5f7deee0fab09329c7.jpg', '2026-03-11 11:31:30'),
(29, 'Nescafe', 8, NULL, 100.15, 9, 'Nescafe Classic Coffee - 100 gm.', 'https://i.pinimg.com/1200x/9b/8a/4c/9b8a4ce1e2b4e011fabe6c2bfb273776.jpg', '2026-03-11 11:35:22'),
(30, 'The Modern Chair', 3, NULL, 7540.06, 3, 'Less noise. More elegance. The kind of chair that makes the room feel calm just by existing.', 'https://i.pinimg.com/736x/70/c1/fd/70c1fd16c517351af878470233d5cd93.jpg', '2026-03-11 11:38:51'),
(31, 'Air Purifier For Better Living', 3, NULL, 1600.04, 7, 'Your wellness girl glow-up starts with your environment ✨ This bestselling air purifier is perfect for bedrooms, apartments, and small spaces. Cleaner air = better sleep, clearer skin, less allergies. It’s one of those quiet upgrades that instantly makes your space feel fresher and calmer.', 'https://i.pinimg.com/736x/eb/a0/af/eba0af03fedd217a516d38997eca6068.jpg', '2026-03-11 11:41:58'),
(32, 'Pastel Bedroom Night Lights', 3, NULL, 1200.04, 6, 'Transform your bedroom into a serene oasis with soft pastel night lights. These gentle glows create a calming atmosphere that enhances relaxation and sleep. Ideal for cozy evenings, they add a touch of style to your decor. Illuminate your space with these enchanting lights.', 'https://i.pinimg.com/1200x/90/8a/29/908a29c2256aefbf8cd1f27f0e3ddb2e.jpg', '2026-03-11 11:44:45'),
(33, 'Nordic Round Side Table Set', 3, NULL, 4500.04, 4, 'A elegant set of minimalist round side tables crafted from natural oak wood, featuring a clean Scandinavian design that effortlessly blends style and functionality into any living space.', 'https://i.pinimg.com/736x/d6/63/7e/d6637e159bca4856edf0f6bb667a204a.jpg', '2026-03-11 11:55:47'),
(34, 'SS Master 7000 – Built for Power Hitters', 5, NULL, 2000.06, 6, 'DM to order or drop by our store to feel the power in your hands.', 'https://i.pinimg.com/736x/3e/32/2f/3e322f637a731570adc0e0661f32dd6b.jpg', '2026-03-11 13:47:18'),
(35, 'Cricket Kit', 5, NULL, 5000.02, 5, 'A complete professional cricket kit equipped with premium quality bat, pads, gloves, and helmet, designed to deliver peak performance and maximum protection for every player on the field.', 'https://i.pinimg.com/1200x/a3/c8/f8/a3c8f8fd8afa094003e8710ae3de5db1.jpg', '2026-03-11 13:50:38'),
(36, 'Football', 5, NULL, 2500.06, 6, 'Cristiano Ronaldo & Marcus Rashford May Not Agree With Nikes Crazy New Football', 'https://i.pinimg.com/1200x/09/77/36/09773642d2cde261dfe0aed3fb0019fa.jpg', '2026-03-11 13:52:57'),
(37, 'Badminton', 5, NULL, 500.02, 4, 'Close-up of badminton equipment featuring shuttlecocks and a racket on a blue background with lens flare.', 'https://i.pinimg.com/1200x/bc/e9/f0/bce9f0a26b54ae37478575b3a4b17c2e.jpg', '2026-03-11 13:55:29'),
(38, 'Contemporary Barbie Dream House', 7, NULL, 3500.05, 7, 'Gorgeous contemporary Barbie Dreamhouse.', 'https://i.pinimg.com/1200x/63/dc/c6/63dcc6bc560e92db579619de3459b880.jpg', '2026-03-11 13:57:40'),
(39, 'Shinchan Crayon Figure Toy', 7, NULL, 499.03, 3, 'An adorable Shinchan collectible figure toy with a cute crayon-style design, perfect for kids and anime fans as a fun desk decoration or playful gift.', 'https://i.pinimg.com/1200x/10/50/6c/10506c0877baafb4cf6229f3dd81e17a.jpg', '2026-03-11 14:02:28'),
(40, 'cute panda 🐼', 7, NULL, 799.06, 8, 'A cute and trendy panda printed top crafted from soft, breathable fabric, perfect for a casual everyday look that combines comfort with playful style.', 'https://i.pinimg.com/736x/32/52/98/3252980685ad798cb7379ed6d351dd8b.jpg', '2026-03-11 14:04:06'),
(41, 'Baby Piano', 7, NULL, 850.04, 4, 'Xylophone For Toddlers 1-3,Five Tones Hand Tapping Piano Multi Functional Early Education Sensory Music Instrument Toy For Kids Boys Girls 3 4 5+,Birthday Christmas Gift, Size:12 in, Multicolor', 'https://i.pinimg.com/736x/11/55/8b/11558b24ca9d06fabcad0af8d73a3d98.jpg', '2026-03-11 14:06:24'),
(42, 'Ramayana', 6, NULL, 500.00, 5, 'An epic ancient Hindu scripture narrating the divine journey of Lord Rama, depicting timeless values of truth, devotion, and righteousness through the heroic battle against the demon king Ravana.', 'https://i.pinimg.com/1200x/a8/c0/b6/a8c0b6ec3a4fe464feac8b72a7cef73d.jpg', '2026-03-11 15:39:25'),
(43, 'General Knowledge', 6, NULL, 450.00, 11, 'Official government publication. Covers all government schemes, policies, economy, defence, agriculture, science & technology of India in detail.', 'https://i.pinimg.com/1200x/89/13/d3/8913d31382d6efabc7ff81c11573fd38.jpg', '2026-03-11 17:28:11'),
(44, 'Friendship', 6, NULL, 450.00, 5, 'A beautiful story about friendship, grief, and love. A woman inherits her friend\'s dog after his death and discovers the true meaning of companionship and friendship.', 'https://i.pinimg.com/1200x/e4/fd/74/e4fd74016b36d7465af15ff8d9f22053.jpg', '2026-03-11 17:35:59'),
(45, 'Gujarati Stories Book', 6, NULL, 300.00, 12, 'Jungle Tales with a Lesson: Fun and Wise Stories for Kids in Easy Gujarati with Colorful Illustrations', 'https://i.pinimg.com/1200x/0e/53/c5/0e53c5105079aeed440fe426e6e05d39.jpg', '2026-03-11 17:40:04'),
(46, 'Woman Shoes', 2, NULL, 800.00, 10, 'Stylish black & cream color combination, Chunky thick white platform sole for extra height,Perforated toe box design for breathability, Pull tab at heel for easy wearing.', 'https://i.pinimg.com/1200x/b2/d7/3a/b2d73a01e91a695343d7db21b9116aba.jpg', '2026-03-11 17:51:02'),
(47, 'Purse', 2, NULL, 1200.00, 10, 'Casual Tote Bag is a spacious everyday bag perfect for college, shopping, and daily use. It is made with canvas or synthetic material and has multiple compartments for easy organization.', 'https://i.pinimg.com/736x/ca/64/d9/ca64d90081b931c08f4c7129f766449a.jpg', '2026-03-11 17:55:40'),
(48, 'Cap', 2, NULL, 300.00, 13, 'This adorable cat ear baseball cap is one of the most trendy and cute fashion accessories available for girls and young women today. The cap features a very unique and playful cat face design.', 'https://i.pinimg.com/1200x/68/89/56/68895644f75127f9cea5779d9d77d5e8.jpg', '2026-03-11 17:59:45'),
(49, 'Mini Party Gowns', 2, NULL, 1800.17, 13, 'Simple Navy Blue Short Homecoming Dress Ruffle Mini Party Gowns Custom Made Women Party Gowns Short Graduation Dress Y2123', 'https://www.zapdress.com/cdn/shop/files/P2EMEMULG__5FB64G0BG0.png?v=1772549482&width=720', '2026-03-11 18:03:32'),
(50, 'Pistachios', 8, NULL, 250.06, 4, 'Pistachios are small, delicious, and highly nutritious green nuts packed with protein, healthy fats, fiber, vitamins, and minerals that are extremely beneficial for heart health, weight management, and overall body wellness. They have a naturally sweet and buttery flavor with a satisfying crunch making them one of the most popular and loved snacks enjoyed by people of all ages around the world.', 'https://i.pinimg.com/736x/b8/cf/b4/b8cfb457146e5df4dae3198f25d24e45.jpg', '2026-03-12 16:33:37'),
(51, 'Mixed Vegetables', 8, NULL, 150.25, 6, 'Mixed vegetables are a colorful and nutritious combination of various fresh vegetables like carrots, peas, beans, corn, capsicum, and broccoli that are loaded with essential vitamins, minerals, antioxidants, and fiber which are extremely beneficial for overall health and immunity. They are incredibly versatile and can be used in a wide variety of dishes like soups, stir fries, curries, rice, and salads making them an essential and healthy ingredient in every kitchen around the world.', 'https://i.pinimg.com/1200x/20/99/27/209927ee4efd5c16b7986509ba6cdbc0.jpg', '2026-03-12 16:36:33'),
(52, 'Bay Leaves', 8, NULL, 120.31, 8, 'Bay leaves are aromatic dried herbs widely used in Indian and international cooking to add a warm, subtle, and distinctive flavor and fragrance to curries, biryanis, soups, and stews.', 'https://i.pinimg.com/1200x/b0/51/c5/b051c5a5d27db24b66b5933a7ae0e4b0.jpg', '2026-03-12 16:38:50'),
(53, 'Organic Moringa Powder', 8, NULL, 315.13, 6, 'Discover clean and eco-inspired moringa powder packaging design ideas featuring kraft textures, earthy tones, and minimal layouts perfect for organic brands', 'https://i.pinimg.com/736x/79/4e/82/794e823595d65a1acddc4a83b69a3d12.jpg', '2026-03-12 16:41:43'),
(54, 'vintage Aesthetic Wall Clock', 3, NULL, 700.11, 5, 'A vintage-style wall clock with a rustic design that adds warmth and character to any room. Perfect for bedrooms, study rooms, or living spaces where you want a calm and aesthetic vibe. A timeless decor piece that blends functionality with style.', 'https://i.pinimg.com/736x/43/1b/b3/431bb3eb082c2e9f5a9a127097af9779.jpg', '2026-03-12 16:45:25'),
(55, 'Hand-Tufted Wool Rug', 3, NULL, 815.15, 2, 'Crafted from high-quality hand-tufted wool with a cotton base, this rug features a striking modern design that brings a bold yet elegant touch to any space.', 'https://i.pinimg.com/1200x/de/f1/9a/def19aa3274018ad166cf39171dd959a.jpg', '2026-03-12 16:48:45'),
(56, 'Decorative Deer Figurines with Stacked Pebble Vase Set', 3, NULL, 1200.25, 8, 'This stunning home decor set features two elegant white and brown deer figurines with golden antlers placed on either side of a beautifully designed stacked pebble shaped vase in brown and cream colors holding gorgeous artificial cherry blossom branches.', 'https://i.pinimg.com/1200x/61/ba/d2/61bad26b1bcbdb0d6a40b48fa64f69a8.jpg', '2026-03-12 16:52:19'),
(57, 'Dream Catcher', 3, NULL, 750.05, 12, 'Transforming your space into a witchy haven is easier than you think. With the right wall decor, you can evoke an atmosphere rich in mystique and charm.', 'https://i.pinimg.com/1200x/f9/af/7f/f9af7fda4d6e1bdaaf67f188728ab172.jpg', '2026-03-12 16:56:51'),
(58, 'Hocky Stick', 5, NULL, 2400.27, 4, 'Dismantle their perceptions and discover the wonders of an elite performance with our premium 8k Hexagon carbon sticks🏑. It\'s weaved to give you the ideal feel of supreme stiffness.', 'https://i.pinimg.com/1200x/04/f4/c8/04f4c87588dcabb19a2a0be82b9173bd.jpg', '2026-03-12 17:01:51'),
(59, 'Football Bag', 5, NULL, 600.07, 6, 'A football bag is a large and durable sports bag specially designed to carry all football equipment including football boots, jersey, shin guards, gloves, water bottle, and other essential accessories in one organized and convenient bag.', 'https://i.pinimg.com/736x/e9/22/12/e9221255fd8b34b277863d27ed71590f.jpg', '2026-03-12 17:06:07'),
(60, 'Yoga Mat', 5, NULL, 450.13, 10, 'Shop PAIDU Non-Slip Anti-Tear Extra Thick POE Yoga Mat - 183x61x10cm, All Ages, Carry Strap - Yoga, Pilates & Fitness (Deep green+Gray).', 'https://i.pinimg.com/1200x/d7/e3/73/d7e3736121e7c00060dd2125421511dc.jpg', '2026-03-12 17:09:22'),
(61, 'WeGym Exercise Block', 5, NULL, 760.17, 4, 'Lightweight EVA foam blocks for balance, flexibility, and support in yoga or fitness routines.', 'https://i.pinimg.com/1200x/c1/f0/8a/c1f08a654e1a8048ba13c42a7cfe8431.jpg', '2026-03-12 17:12:41'),
(62, 'Army Military Tank & Soldier Figure Playset', 7, NULL, 2340.16, 6, 'This exciting army military playset includes a detailed green military battle tank with a US flag and star markings along with approximately 10 to 12 plastic army soldier figures in various action poses like shooting, crawling, standing, and aiming making it a very thrilling and adventurous toy for boys.', 'https://i.pinimg.com/736x/66/71/cd/6671cdb689cfe03cf357816b29d0613c.jpg', '2026-03-12 17:27:29'),
(63, 'WOW Generation DIY Nail Kit', 7, NULL, 1000.18, 3, 'WOW Generation DIY Nail Kit is a fun and creative nail art set specially designed for girls aged 4 and above that includes more than 150 pieces such as scented artificial nails, nail polish, nail stickers, nail gems, and various nail art accessories for a complete at home manicure experience.', 'https://i.pinimg.com/736x/2b/49/b5/2b49b59d784eb3b04d06c2b2576d0a15.jpg', '2026-03-13 17:10:47'),
(64, 'Rong Fei Snakes & Ladders and Ludo Giant Game Combo Set', 7, NULL, 2000.09, 5, 'This fantastic combo board game set by Rong Fei includes two classic and most loved games which are Snakes & Ladders and Ludo Giant Game both coming in a convenient folding chess box design with dice and colorful playing pieces making it a perfect parent and child game for 2 to 4 players aged 3 years and above.', 'https://i.pinimg.com/1200x/fc/84/89/fc84896da37cb65e2df1e339e4c37751.jpg', '2026-03-13 17:15:19'),
(65, 'Green Army Soldier Figure Toy', 7, NULL, 500.15, 5, 'This is a classic green plastic army soldier figure toy depicting a kneeling military soldier wearing a helmet and uniform while aiming a bazooka rocket launcher in a very realistic and detailed action pose making it an exciting and adventurous toy for young boys.', 'https://i.pinimg.com/736x/0e/a7/0e/0ea70e7e637adc4c830dfce42d9ef97a.jpg', '2026-03-13 17:21:34');

-- --------------------------------------------------------

--
-- Table structure for table `subcategories`
--

CREATE TABLE `subcategories` (
  `id` int(11) NOT NULL,
  `subcat_name` varchar(80) NOT NULL,
  `category_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `first_name` varchar(80) NOT NULL,
  `last_name` varchar(80) NOT NULL,
  `username` varchar(80) NOT NULL,
  `email` varchar(120) NOT NULL,
  `password` varchar(255) NOT NULL,
  `created_at` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `first_name`, `last_name`, `username`, `email`, `password`, `created_at`) VALUES
(1, 'vibhuti', 'chauhan', 'vibhuti', 'vibhuti14@gmail.com', 'scrypt:32768:8:1$yC86Ip6I8Tl1U2Yj$941503d64d527ae3b821bae2ad7559028557601e007ec733e7111f27202d404b19239b9e537b7222bec160531d75087d2fe2428e4944b5925dee7401e3b0dd81', '2026-03-10 10:33:55'),
(2, 'pooja', 'kava', 'pooja', 'pooja@gmail.com', 'scrypt:32768:8:1$4QEn4hUHBaYGYMM6$f70ee6eda0234ddbbae3228ac1a374bedd22f2c38815cf9ee1f9dbbca92fdfddfff399689993a639a03b2a1814c9aca53b2f7e1a5a2b9916fde5efd927add259', '2026-03-11 13:21:57');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `admin_users`
--
ALTER TABLE `admin_users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `username` (`username`);

--
-- Indexes for table `cart_items`
--
ALTER TABLE `cart_items`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`),
  ADD KEY `product_id` (`product_id`);

--
-- Indexes for table `categories`
--
ALTER TABLE `categories`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `name` (`name`);

--
-- Indexes for table `orders`
--
ALTER TABLE `orders`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `order_items`
--
ALTER TABLE `order_items`
  ADD PRIMARY KEY (`id`),
  ADD KEY `order_id` (`order_id`),
  ADD KEY `product_id` (`product_id`);

--
-- Indexes for table `products`
--
ALTER TABLE `products`
  ADD PRIMARY KEY (`id`),
  ADD KEY `category` (`category`),
  ADD KEY `subcategory` (`subcategory`);

--
-- Indexes for table `subcategories`
--
ALTER TABLE `subcategories`
  ADD PRIMARY KEY (`id`),
  ADD KEY `category_id` (`category_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `username` (`username`),
  ADD UNIQUE KEY `email` (`email`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `admin_users`
--
ALTER TABLE `admin_users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `cart_items`
--
ALTER TABLE `cart_items`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT for table `categories`
--
ALTER TABLE `categories`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `orders`
--
ALTER TABLE `orders`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `order_items`
--
ALTER TABLE `order_items`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `products`
--
ALTER TABLE `products`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=66;

--
-- AUTO_INCREMENT for table `subcategories`
--
ALTER TABLE `subcategories`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `cart_items`
--
ALTER TABLE `cart_items`
  ADD CONSTRAINT `cart_items_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `cart_items_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `orders`
--
ALTER TABLE `orders`
  ADD CONSTRAINT `orders_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `order_items`
--
ALTER TABLE `order_items`
  ADD CONSTRAINT `order_items_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `order_items_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `products`
--
ALTER TABLE `products`
  ADD CONSTRAINT `products_ibfk_1` FOREIGN KEY (`category`) REFERENCES `categories` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `products_ibfk_2` FOREIGN KEY (`subcategory`) REFERENCES `subcategories` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `subcategories`
--
ALTER TABLE `subcategories`
  ADD CONSTRAINT `subcategories_ibfk_1` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
