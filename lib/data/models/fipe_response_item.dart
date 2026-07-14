class FipeResponseItem {
  final String codigo;
  final String nome;

  const FipeResponseItem({required this.codigo, required this.nome});

  factory FipeResponseItem.fromJson(Map<String, dynamic> json) {
    final codigo = json['codigo'];
    final nome = json['nome'];
    if (codigo != null && nome is String) {
      return FipeResponseItem(codigo: codigo.toString(), nome: nome);
    }
    throw const FormatException('Failed to parse FipeResponseItem');
  }

  Map<String, dynamic> toJson() => {'codigo': codigo, 'nome': nome};

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FipeResponseItem &&
          runtimeType == other.runtimeType &&
          codigo == other.codigo;

  @override
  int get hashCode => codigo.hashCode;
}
