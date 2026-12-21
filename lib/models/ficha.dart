// models/ficha.dart

/// Um resultado mostrado como ficha: um título e pares rótulo/valor. É o
/// que os cartões das seções Cidades e Mesa exibem e exportam.
abstract interface class Ficha {
  String get titulo;
  List<MapEntry<String, String>> campos();
}
