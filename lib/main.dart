import 'package:flutter/material.dart';

// -----------------------------------------------------------------------------
// 🔥 EXERCÍCIO FINAL: O WIDGET GIGANTE
// 
// INSTRUÇÕES PARA O ALUNO:
// Este arquivo contém uma página completa de "Checkout de Carrinho".
// Ela viola GRAVEMENTE os princípios SOLID (especialmente SRP e DIP).
//
// SEU DESAFIO:
// Refatorar este código separando-o em classes distintas com responsabilidades
// únicas (UI, Regra de Negócio/Estado, Repositório/API).
// Você NÃO deve mudar o funcionamento do App para o usuário final, apenas 
// a organização e qualidade do código.
// -----------------------------------------------------------------------------

class CartCheckoutPage extends StatefulWidget {
  const CartCheckoutPage({super.key});

  @override
  State<CartCheckoutPage> createState() => _CartCheckoutPageState();
}

class _CartCheckoutPageState extends State<CartCheckoutPage> {
  // --- ESTADO DO CARRINHO ---
  List<Map<String, dynamic>> cartItems = [];
  double totalPrice = 0.0;
  bool isLoadingCart = false;
  String? cartErrorMessage;

  // --- ESTADO DO FORMULÁRIO DE ENDEREÇO ---
  final _formKey = GlobalKey<FormState>();
  final _cepController = TextEditingController();
  final _streetController = TextEditingController();
  String? addressErrorMessage;
  bool isSearchingCep = false;

  // --- ESTADO DO PAGAMENTO ---
  bool isProcessingPayment = false;

  @override
  void initState() {
    super.initState();
    _loadCart(); // Carrega o carrinho ao iniciar
  }

  @override
  void dispose() {
    _cepController.dispose();
    _streetController.dispose();
    super.dispose();
  }

  // ===========================================================================
  // ❌ VIOLAÇÃO DE SRP: MÉTODOS DE REGRA DE NEGÓCIO E API DENTRO DA UI
  // ===========================================================================

  // Ação 1: Busca dados do Carrinho (Simulando API)
  Future<void> _loadCart() async {
    setState(() {
      isLoadingCart = true;
      cartErrorMessage = null;
    });

    try {
      // Simula delay de rede
      await Future.delayed(const Duration(seconds: 2));
      
      // Simula resposta da API
      setState(() {
        cartItems = [
          {"id": 1, "name": "Notebook Gamer", "price": 4500.00, "quantity": 1},
          {"id": 2, "name": "Mouse Sem Fio", "price": 150.00, "quantity": 2},
          {"id": 3, "name": "Monitor 24'", "price": 1200.00, "quantity": 1},
        ];
        _calculateTotal();
        isLoadingCart = false;
      });
    } catch (e) {
      setState(() {
        isLoadingCart = false;
        cartErrorMessage = "Falha ao carregar carrinho.";
      });
    }
  }

  // Ação 2: Altera quantidade (Regra de Negócio Local)
  void _updateQuantity(int itemId, int newQuantity) {
    setState(() {
      final itemIndex = cartItems.indexWhere((item) => item['id'] == itemId);
      if (itemIndex != -1 && newQuantity > 0) {
        cartItems[itemIndex]['quantity'] = newQuantity;
        _calculateTotal();
      } else if (newQuantity == 0) {
        cartItems.removeAt(itemIndex);
        _calculateTotal();
      }
    });
  }

  // Auxiliar: Cálculo de Total
  void _calculateTotal() {
    totalPrice = cartItems.fold(0, (sum, item) => sum + (item['price'] * item['quantity']));
  }

  // Ação 3: Busca CEP (Simulando API Externa)
  Future<void> _searchCep() async {
    final cep = _cepController.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (cep.length != 8) {
      setState(() => addressErrorMessage = "CEP Inválido");
      return;
    }

    setState(() {
      isSearchingCep = true;
      addressErrorMessage = null;
      _streetController.clear();
    });

    try {
      // Simula delay de busca de CEP
      await Future.delayed(const Duration(seconds: 1));
      
      // Simula resposta (ViaCEP mockado)
      if (cep == "38400000") { // Exemplo Uberlândia
        setState(() {
          _streetController.text = "Avenida Floriano Peixoto";
          isSearchingCep = false;
        });
      } else {
        throw Exception("CEP não encontrado");
      }
    } catch (e) {
      setState(() {
        isSearchingCep = false;
        addressErrorMessage = "Erro ao buscar CEP.";
      });
    }
  }

  // Ação 4: Processar Pagamento e Finalizar (Regra de Negócio Complexa)
  Future<void> _finalizeCheckout() async {
    // 1. Valida Formulário de UI
    if (!_formKey.currentState!.validate()) {
      _showSnackBar("Por favor, preencha o endereço.");
      return;
    }

    // 2. Valida Regra de Negócio (Carrinho Vazio)
    if (cartItems.isEmpty) {
      _showSnackBar("Seu carrinho está vazio.");
      return;
    }

    setState(() => isProcessingPayment = true);

    try {
      // Simula Gateway de Pagamento
      await Future.delayed(const Duration(seconds: 3));
      
      // Simula Sucesso
      setState(() => isProcessingPayment = false);
      
      // 3. Ação de Navegação direta
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const SuccessPage()),
        );
      }
    } catch (e) {
      setState(() => isProcessingPayment = false);
      _showSnackBar("Erro no pagamento. Tente novamente.");
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  // ===========================================================================
  // ❌ VIOLAÇÃO DE SRP: UI EXTREMAMENTE COMPLEXA E MISTURADA NO MESMO BUILD
  // ===========================================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Finalizar Compra")),
      body: isProcessingPayment
          ? const Center(child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text("Processando seu pagamento..."),
              ],
            ))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- SEÇÃO 1: O CARRINHO ---
                  const Text("Seu Carrinho", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  _buildCartSection(),
                  const Divider(height: 32),

                  // --- SEÇÃO 2: ENDEREÇO DE ENTREGA ---
                  const Text("Endereço de Entrega", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  _buildAddressForm(),
                  const Divider(height: 32),

                  // --- SEÇÃO 3: RESUMO E BOTÃO FINAL ---
                  _buildSummaryAndCheckoutButton(),
                ],
              ),
            ),
    );
  }

  // Widget Auxiliar de UI (Carrinho) - Ainda acoplado ao estado local
  Widget _buildCartSection() {
    if (isLoadingCart) return const Center(child: CircularProgressIndicator());
    if (cartErrorMessage != null) return Text(cartErrorMessage!, style: const TextStyle(color: Colors.red));
    if (cartItems.isEmpty) return const Text("Carrinho vazio.");

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: cartItems.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final item = cartItems[index];
        return Card(
          child: ListTile(
            title: Text(item['name']),
            subtitle: Text("R\$ ${item['price'].toStringAsFixed(2)}"),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                  onPressed: () => _updateQuantity(item['id'], item['quantity'] - 1),
                ),
                Text("${item['quantity']}", style: const TextStyle(fontSize: 16)),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline, color: Colors.green),
                  onPressed: () => _updateQuantity(item['id'], item['quantity'] + 1),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Widget Auxiliar de UI (Formulário) - Acoplado a controllers e lógica de CEP
  Widget _buildAddressForm() {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _cepController,
                  decoration: const InputDecoration(labelText: "CEP (Tente 38400000)", border: OutlineInputBorder()),
                  keyboardType: TextInputType.number,
                  validator: (value) => value == null || value.isEmpty ? "Obrigatório" : null,
                ),
              ),
              const SizedBox(width: 8),
              isSearchingCep 
                ? const CircularProgressIndicator()
                : ElevatedButton(onPressed: _searchCep, child: const Text("Buscar")),
            ],
          ),
          if (addressErrorMessage != null) 
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(addressErrorMessage!, style: const TextStyle(color: Colors.red)),
            ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _streetController,
            decoration: const InputDecoration(labelText: "Rua/Avenida", border: OutlineInputBorder()),
            validator: (value) => value == null || value.isEmpty ? "Obrigatório" : null,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryAndCheckoutButton() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text("Total:", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text("R\$ ${totalPrice.toStringAsFixed(2)}", style: const TextStyle(fontSize: 20, color: Colors.green, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _finalizeCheckout,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
            child: const Text("FINALIZAR COMPRA", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }
}

// 🔥 TELA DE SUCESSO MOCKADA (Para teste de navegação)
class SuccessPage extends StatelessWidget {
  const SuccessPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 100),
            const Text("Pedido Finalizado!", style: TextStyle(fontSize: 24)),
            ElevatedButton(onPressed: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const CartCheckoutPage())), child: const Text("Voltar"))
          ],
        ),
      ),
    );
  }
}