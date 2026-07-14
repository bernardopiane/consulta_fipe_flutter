class VehicleInfo {
  final String valor;
  final String marca;
  final String modelo;
  final int anoModelo;
  final String combustivel;
  final String codigoFipe;
  final String mesReferencia;
  final int tipoVeiculo;
  final String siglaCombustivel;

  const VehicleInfo({
    required this.valor,
    required this.marca,
    required this.modelo,
    required this.anoModelo,
    required this.combustivel,
    required this.codigoFipe,
    required this.mesReferencia,
    required this.tipoVeiculo,
    required this.siglaCombustivel,
  });

  factory VehicleInfo.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'Valor': final String valor,
        'Marca': final String marca,
        'Modelo': final String modelo,
        'AnoModelo': final int anoModelo,
        'Combustivel': final String combustivel,
        'CodigoFipe': final String codigoFipe,
        'MesReferencia': final String mesReferencia,
        'TipoVeiculo': final int tipoVeiculo,
        'SiglaCombustivel': final String siglaCombustivel,
      } =>
        VehicleInfo(
          valor: valor,
          marca: marca,
          modelo: modelo,
          anoModelo: anoModelo,
          combustivel: combustivel,
          codigoFipe: codigoFipe,
          mesReferencia: mesReferencia,
          tipoVeiculo: tipoVeiculo,
          siglaCombustivel: siglaCombustivel,
        ),
      _ => throw const FormatException('Failed to parse VehicleInfo'),
    };
  }

  Map<String, dynamic> toJson() => {
        'Valor': valor,
        'Marca': marca,
        'Modelo': modelo,
        'AnoModelo': anoModelo,
        'Combustivel': combustivel,
        'CodigoFipe': codigoFipe,
        'MesReferencia': mesReferencia,
        'TipoVeiculo': tipoVeiculo,
        'SiglaCombustivel': siglaCombustivel,
      };
}
