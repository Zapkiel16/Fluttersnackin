import '../models/models.dart';

List<Product> createDemoProducts() => [
      // ==================== MAKANAN ====================
      Product(
        id: 1,
        name: 'Keripik Pisang',
        desc: 'Renyah dan manis untuk teman santai.',
        price: 12000,
        stock: 24,
        imageUrl:
            'https://image.idn.media/post/20251128/1000064595_2622ebf2-dff9-40be-aaa6-51ab311d370b.jpg',
        category: 'Makanan',
      ),
      Product(
        id: 2,
        name: 'Basreng Pedas',
        desc: 'Bakso goreng renyah berbumbu pedas.',
        price: 10000,
        stock: 18,
        imageUrl:
            'https://ukhtiosaka.com/wp-content/uploads/2024/01/basreng-new.webp',
        category: 'Makanan',
      ),
      Product(
        id: 3,
        name: 'Cookies Cokelat',
        desc: 'Cookies choco chip.',
        price: 15000,
        stock: 12,
        imageUrl:
            'https://images.unsplash.com/photo-1499636136210-6f4ee915583e?auto=format&fit=crop&w=900&q=85',
        category: 'Makanan',
      ),
      Product(
        id: 4,
        name: 'Makaroni Gurih',
        desc: 'Camilan gurih setiap saat.',
        price: 9000,
        stock: 30,
        imageUrl:
            'https://awsimages.detik.net.id/community/media/visual/2016/10/29/ee7d96fe-699a-4032-ab9e-a3d736e9673b_43.jpg?w=480',
        category: 'Makanan',
      ),
      Product(
        id: 5,
        name: 'Keripik Singkong',
        desc: 'Tipis, renyah, dan gurih.',
        price: 11000,
        stock: 20,
        imageUrl:
            'https://asset.kompas.com/crops/GhLGTIY-lWbAa9eoj98yc7FJIJU=/0x0:1052x701/1200x800/data/photo/2025/09/26/68d60bf3c78f0.jpg',
        category: 'Makanan',
      ),
      Product(
        id: 6,
        name: 'Kacang Panggang',
        desc: 'Camilan klasik.',
        price: 13000,
        stock: 15,
        imageUrl:
            'https://image.made-in-china.com/202f0j00KuWqvSHRABpC/Raw-Peanutroasted-Peanut-Nut-Snack-Nut-Snack.webp',
        category: 'Makanan',
      ),

      // ==================== MINUMAN ====================
      Product(
        id: 7,
        name: 'Air Mineral',
        desc: 'Air mineral segar untuk menemani aktivitasmu.',
        price: 4000,
        stock: 40,
        imageUrl:
            'https://images.alodokter.com/dk0z4ums3/image/upload/v1778578579/attached_image/air-mineral-yang-baik-untuk-kesehatan-3-alodokter.jpg',
        category: 'Minuman',
      ),
      Product(
        id: 8,
        name: 'Teh Botol',
        desc: 'Teh manis dalam kemasan yang praktis.',
        price: 5000,
        stock: 30,
        imageUrl:
            'https://siliwangibolukukus.com/wp-content/uploads/2020/09/teh-botol.png',
        category: 'Minuman',
      ),
      Product(
        id: 9,
        name: 'Susu UHT Cokelat',
        desc: 'Susu UHT rasa cokelat yang nikmat.',
        price: 7000,
        stock: 25,
        imageUrl:
            'https://p16-oec-sg.ibyteimg.com/tos-alisg-i-aphluv4xwc-sg/img/VqbcmM/2021/8/8/bdbcaee1-dd78-4383-a8eb-9db0da8730d7.jpg~tplv-aphluv4xwc-resize-jpeg:700:0.jpg',
        category: 'Minuman',
      ),
      Product(
        id: 10,
        name: 'Susu UHT Full Cream',
        desc: 'Susu dengan rasa creamy untuk dinikmati kapan saja.',
        price: 7000,
        stock: 22,
        imageUrl:
            'https://img.sayurbox.com/f6ed1efcd497b6efc8f741f6241f9121?tr=f-auto,w-360',
        category: 'Minuman',
      ),
      Product(
        id: 11,
        name: 'Jus Jeruk',
        desc: 'Minuman jeruk dengan rasa segar.',
        price: 8000,
        stock: 18,
        imageUrl:
            'https://smb-padiumkm-images-public-prod.oss-ap-southeast-5.aliyuncs.com/product/image/09082025/631a630d8755a8a989621dd4/6896c3cf4dae5bd856c7a960/4319ed022f899809412863bdfce598.png',
        category: 'Minuman',
      ),
      Product(
        id: 12,
        name: 'Kopi Susu',
        desc: 'Perpaduan kopi dan susu untuk teman beraktivitas.',
        price: 10000,
        stock: 20,
        imageUrl:
            'https://image.astronauts.cloud/product-images/2026/7/1848329430c2d6c45_a300872a-b89b-4e46-94d8-25146536d2c0_900x900.jpg',
        category: 'Minuman',
      ),
    ];

class DemoAccount {
  const DemoAccount(this.password, this.user);

  final String password;
  final User user;
}

const demoAccounts = [
  DemoAccount(
    'admin123',
    User(
      name: 'Admin SnackinAja',
      email: 'admin@snackinaja.test',
      phone: '081234567890',
      isAdmin: true,
    ),
  ),
  DemoAccount(
    'user123',
    User(
      name: 'Pengguna SnackinAja',
      email: 'user@snackinaja.test',
      phone: '081234567891',
      isAdmin: false,
    ),
  ),
];
