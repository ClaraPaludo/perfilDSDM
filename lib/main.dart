import 'package:flutter/material.dart';

// PONTO DE ENTRADA DO APP
void main() {
  runApp(MyApp()); // Inicia o app chamando o widget raiz
}

// WIDGET PRINCIPAL
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // Remove faixa debug
      home: TelaHome(), // Define tela inicial
    );
  }
}

// CLASSE MODELO (DADOS)
class Item {
  String titulo;     // Nome do item
  String tempo;      // Tempo de duração
  String descricao;  // Descrição

  // Construtor
  Item(this.titulo, this.tempo, this.descricao);
}

// TELA HOME
class TelaHome extends StatefulWidget {
  @override
  State<TelaHome> createState() => _TelaHomeState();
}

class _TelaHomeState extends State<TelaHome> {

  // Listas que armazenam os dados
  List<Item> experiencias = [];
  List<Item> projetos = [];
  List<Item> escolaridade = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100], // Fundo

      appBar: AppBar(
        title: Text("Clara Paludo :)"),
        backgroundColor: const Color.fromARGB(255, 160, 117, 235),
        centerTitle: true,
      ),

      body: Center(
        child: AnimatedContainer(
          // Container animado (suaviza mudanças de layout)
          duration: Duration(milliseconds: 400),

          width: 320,
          padding: EdgeInsets.all(20),

          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),

            boxShadow: [
              BoxShadow(
                blurRadius: 10,
                color: Colors.black12,
                offset: Offset(0, 5),
              )
            ],
          ),

          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              // Foto com opacidade
              Opacity(
                opacity: 0.9,
                child: CircleAvatar(
                  radius: 50,
                  backgroundImage: AssetImage('image/fotominha.jpg'),
                ),
              ),

              SizedBox(height: 25),

              // Botões reutilizáveis
              botao("Experiência", experiencias),
              botao("Projetos", projetos),
              botao("Escolaridade", escolaridade),
            ],
          ),
        ),
      ),
    );
  }

  // BOTÃO REUTILIZÁVEL
  Widget botao(String texto, List<Item> lista) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),

      child: SizedBox(
        width: double.infinity,
        height: 50,

        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color.fromARGB(255, 255, 205, 54),

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),

          onPressed: () async {
            // Navega para outra tela e espera retorno
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => TelaLista(texto, lista),
              ),
            );

            // Atualiza tela quando voltar
            if (result != null) setState(() {});
          },

          child: Text(
            texto,
            style: TextStyle(
              color: const Color.fromARGB(255, 97, 30, 212),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}

// TELA DE LISTA
class TelaLista extends StatefulWidget {

  final String titulo; // Nome da tela
  final List<Item> lista; // Lista recebida

  TelaLista(this.titulo, this.lista);

  @override
  State<TelaLista> createState() => _TelaListaState();
}

class _TelaListaState extends State<TelaLista> {

  // Controle da AnimatedList (permite animar inserção/remoção)
  final GlobalKey<AnimatedListState> listKey = GlobalKey();

  List<Item> lista = []; // Lista local

  // Controllers capturam texto digitado
  TextEditingController titulo = TextEditingController();
  TextEditingController tempo = TextEditingController();
  TextEditingController descricao = TextEditingController();

  int? indexEditando; // Guarda índice do item em edição

  @override
  void initState() {
    super.initState();

    // Cria cópia da lista original (evita modificar direto)
    lista = List.from(widget.lista);
  }

  // ABRIR MODAL
  void abrirModal({Item? item, int? index}) {

    if (item != null) {
      // EDITANDO

      titulo.text = item.titulo;
      tempo.text = item.tempo;
      descricao.text = item.descricao;

      indexEditando = index;
    } else {
      // NOVO ITEM

      titulo.clear();
      tempo.clear();
      descricao.clear();

      indexEditando = null;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),

      builder: (_) {
        return Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom),

          child: Container(
            padding: EdgeInsets.all(16),

            child: SingleChildScrollView(
              child: Column(
                children: [

                  Text(
                    "Novo Cadastro",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: const Color.fromARGB(255, 160, 117, 235),
                    ),
                  ),

                  SizedBox(height: 10),

                  campo("Nome do Serviço", titulo),
                  campo("Tempo que permaneceu", tempo),
                  campo("Descrição", descricao),

                  SizedBox(height: 10),

                  ElevatedButton(
                    onPressed: () {
                      salvar(); // Salva dados
                      Navigator.pop(context); // Fecha modal
                    },
                    child: Text("Salvar"),
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // SALVAR ITEM
  void salvar() {

    if (titulo.text.isEmpty) return;

    if (indexEditando == null) {
      // NOVO ITEM

      final item = Item(titulo.text, tempo.text, descricao.text);

      lista.add(item);

      // Anima inserção
      listKey.currentState?.insertItem(lista.length - 1);
    } else {
      // EDITAR ITEM

      lista[indexEditando!] =
          Item(titulo.text, tempo.text, descricao.text);
    }

    titulo.clear();
    tempo.clear();
    descricao.clear();

    indexEditando = null;
  }

  // DELETAR ITEM
  void deletar(int index) {

    final removed = lista.removeAt(index);

    // Anima remoção
    listKey.currentState?.removeItem(
      index,
      (context, animation) => buildItem(removed, animation),
    );
  }

  // ITEM DA LISTA
  Widget buildItem(Item item, Animation<double> animation) {

    return SizeTransition(
      sizeFactor: animation, // Anima crescimento

      child: AnimatedContainer(
        duration: Duration(milliseconds: 300),

        margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),

        child: Card(
          elevation: 6,

          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15)),

          child: ListTile(
            title: Text(item.titulo,
                style: TextStyle(fontWeight: FontWeight.bold)),

            subtitle: Text("${item.tempo}\n${item.descricao}"),

            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [

                // EDITAR
                IconButton(
                  icon: Icon(Icons.edit, color: Colors.blue),
                  onPressed: () =>
                      abrirModal(item: item, index: lista.indexOf(item)),
                ),

                // DELETAR
                IconButton(
                  icon: Icon(Icons.delete, color: Colors.red),
                  onPressed: () => deletar(lista.indexOf(item)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // CAMPO DE TEXTO
  Widget campo(String label, TextEditingController controller) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5),

      child: TextField(
        controller: controller,

        decoration: InputDecoration(
          labelText: label,

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  // BUILD FINAL
  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        title: Text(widget.titulo),
        backgroundColor: const Color.fromARGB(255, 160, 117, 235),
      ),

      body: AnimatedContainer(
        duration: Duration(milliseconds: 400),

        child: AnimatedList(
          key: listKey,
          initialItemCount: lista.length,

          itemBuilder: (context, index, animation) {
            return buildItem(lista[index], animation);
          },
        ),
      ),

      // BOTÕES FLUTUANTES
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,

      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [

          SizedBox(width: 30),

          // BOTÃO CASINHA (HOME)
          FloatingActionButton(
            heroTag: "home",
            mini: true,

            backgroundColor: const Color.fromARGB(255, 255, 205, 54),

            onPressed: () {
              Navigator.pop(context, lista); // Volta e envia dados
            },

            child: Icon(Icons.home,
                color: const Color.fromARGB(255, 160, 117, 235)),
          ),

          // BOTÃO ADICIONAR
          FloatingActionButton(
            heroTag: "add",
            backgroundColor: const Color.fromARGB(255, 160, 117, 235),

            onPressed: () => abrirModal(),

            child: Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}