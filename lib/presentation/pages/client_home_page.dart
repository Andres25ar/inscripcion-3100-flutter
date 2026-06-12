import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


import '../../Data/providers/auth_provider.dart';
import '../widget/app_drawer.dart';

class ClientHomePage extends StatelessWidget {

  const ClientHomePage({super.key});

  @override
  Widget build(BuildContext context) {

    final user =
        context.watch<AuthProvider>().user;

    return Scaffold(

      drawer: const AppDrawer(),

      appBar: AppBar(
        title: const Text(
          'Dashboard',
        ),
      ),


      body: Padding(

        padding: const EdgeInsets.all(20),

        child: GridView.count(

          crossAxisCount: 2,

          crossAxisSpacing: 16,

          mainAxisSpacing: 16,

          children: [

            _card(
              icon: Icons.person,
              title: 'Mi Perfil',
            ),

            _card(
              icon: Icons.shopping_cart,
              title: 'Pedidos',
            ),

            _card(
              icon: Icons.favorite,
              title: 'Favoritos',
            ),

            _card(
              icon: Icons.settings,
              title: 'Configuración',
            ),
          ],
        ),
      ),


    );
  }



  Widget _card({
    required IconData icon,
    required String title,
  }) {

    return Card(

      child: Column(

        mainAxisAlignment:
        MainAxisAlignment.center,

        children: [

          Icon(
            icon,
            size: 50,
          ),

          const SizedBox(height: 16),

          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }



}

class DashboardCard
    extends StatelessWidget {

  final String title;

  final IconData icon;

  const DashboardCard({
    super.key,
    required this.title,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {

    return Card(

      child: InkWell(

        borderRadius:
        BorderRadius.circular(18),

        onTap: () {},

        child: Padding(

          padding:
          const EdgeInsets.all(20),

          child: Column(

            mainAxisAlignment:
            MainAxisAlignment.center,

            children: [

              Icon(
                icon,
                size: 50,
              ),

              const SizedBox(
                height: 16,
              ),

              Text(
                title,
                textAlign:
                TextAlign.center,
                style:
                const TextStyle(
                  fontWeight:
                  FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}