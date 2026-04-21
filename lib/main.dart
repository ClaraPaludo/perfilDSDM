import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: TelaHome(),
    );
  }
}

// ================= MODEL =================
class Item {
  String titulo;
  String tempo;
  String descricao;

  Item(this.titulo, this.tempo, this.descricao);
}

// ================= HOME =================
class TelaHome extends StatefulWidget {
  @override
  State<TelaHome> createState() => _TelaHomeState();
}

class _TelaHomeState extends State<TelaHome> {
  List<Item> experiencias = [];
  List<Item> projetos = [];
  List<Item> escolaridade = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text("Clara Paludo :)"),
        backgroundColor: const Color.fromARGB(255, 160, 117, 235),
        centerTitle: true,
      ),
      body: Center(
        child: AnimatedContainer(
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
              Opacity(
                opacity: 0.9,
                child: CircleAvatar(
                  radius: 50,
                  backgroundImage: AssetImage('image/fotominha.jpg'),
                ),
              ),
              SizedBox(height: 25),

              botao("Experiência", experiencias),
              botao("Projetos", projetos),
              botao("Escolaridade", escolaridade),
            ],
          ),
        ),
      ),
    );
  }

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
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => TelaLista(texto, lista),
              ),
            );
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

// ================= TELA LISTA =================
class TelaLista extends StatefulWidget {
  final String titulo;
  final List<Item> lista;

  TelaLista(this.titulo, this.lista);

  @override
  State<TelaLista> createState() => _TelaListaState();
}

class _TelaListaState extends State<TelaLista> {
  final GlobalKey<AnimatedListState> listKey = GlobalKey();

  List<Item> lista = [];

  TextEditingController titulo = TextEditingController();
  TextEditingController tempo = TextEditingController();
  TextEditingController descricao = TextEditingController();

  int? indexEditando;

  @override
  void initState() {
    super.initState();
    lista = List.from(widget.lista);
  }

  void abrirModal({Item? item, int? index}) {
    if (item != null) {
      titulo.text = item.titulo;
      tempo.text = item.tempo;
      descricao.text = item.descricao;
      indexEditando = index;
    } else {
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
                      salvar();
                      Navigator.pop(context);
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

  void salvar() {
    if (titulo.text.isEmpty) return;

    if (indexEditando == null) {
      final item = Item(titulo.text, tempo.text, descricao.text);
      lista.add(item);
      listKey.currentState?.insertItem(lista.length - 1);
    } else {
      lista[indexEditando!] =
          Item(titulo.text, tempo.text, descricao.text);
    }

    titulo.clear();
    tempo.clear();
    descricao.clear();
    indexEditando = null;
  }

  void deletar(int index) {
    final removed = lista.removeAt(index);
    listKey.currentState?.removeItem(
      index,
      (context, animation) => buildItem(removed, animation),
    );
  }

  Widget buildItem(Item item, Animation<double> animation) {
    return SizeTransition(
      sizeFactor: animation,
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
                IconButton(
                  icon: Icon(Icons.edit, color: Colors.blue),
                  onPressed: () =>
                      abrirModal(item: item, index: lista.indexOf(item)),
                ),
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

      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(width: 30),

          FloatingActionButton(
            heroTag: "home",
            mini: true,
            backgroundColor: const Color.fromARGB(255, 255, 205, 54),
            onPressed: () {
              Navigator.pop(context, lista);
            },
            child: Icon(Icons.home, color: const Color.fromARGB(255, 160, 117, 235)),
          ),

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