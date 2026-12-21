import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';

/// Ilustração em nanquim. Os arquivos já vêm com fundo transparente e
/// tinta sépia, então assentam sobre qualquer tom de papel.
class Ilustracao extends StatelessWidget {
  final String asset;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Alignment alignment;

  const Ilustracao(
    this.asset, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      filterQuality: FilterQuality.medium,
      errorBuilder: (_, _, _) => SizedBox(width: width, height: height),
    );
  }
}

/// Painel de canto vivo com filete duplo, como um quadro de livro.
class Painel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final bool destaque;

  const Painel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color,
    this.destaque = false,
  });

  @override
  Widget build(BuildContext context) {
    final linha = destaque ? AppColors.primary : AppColors.border;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? AppColors.surface,
        border: Border.all(color: linha),
        borderRadius: AppTheme.radius,
      ),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(
              color: linha.withValues(alpha: 0.55),
              width: 0.6,
            ),
          ),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Título de seção em versalete com um fio de rubrica embaixo.
class TituloSecao extends StatelessWidget {
  final String texto;
  final Widget? trailing;
  final String? subtitulo;

  const TituloSecao(this.texto, {super.key, this.trailing, this.subtitulo});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (trailing == null)
            Text(texto, style: AppTheme.display(20))
          else
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.end,
                spacing: 12,
                runSpacing: 4,
                children: [
                  Text(texto, style: AppTheme.display(20)),
                  trailing!,
                ],
              ),
            ),
          const SizedBox(height: 6),
          const Fio(),
          if (subtitulo != null) ...[
            const SizedBox(height: 8),
            Text(subtitulo!, style: Theme.of(context).textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}

/// Fio de rubrica com um losango no meio.
class Fio extends StatelessWidget {
  final double largura;
  const Fio({super.key, this.largura = 56});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: largura,
      height: 7,
      child: CustomPaint(painter: _FioPainter()),
    );
  }
}

class _FioPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 1.2;
    final y = size.height / 2;
    canvas.drawLine(Offset(0, y), Offset(size.width - 10, y), p);
    final path = Path()
      ..moveTo(size.width - 7, y)
      ..lineTo(size.width - 3.5, y - 3.5)
      ..lineTo(size.width, y)
      ..lineTo(size.width - 3.5, y + 3.5)
      ..close();
    canvas.drawPath(path, p..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Linha de ficha: rótulo em versalete pequeno e o valor logo abaixo.
/// O valor vai como está: texto cru das tabelas passa por `ajustarTexto`
/// antes, e o de um [Campo] já chega ajustado (o ajuste não pode rodar
/// duas vezes).
class LinhaFicha extends StatelessWidget {
  final String rotulo;
  final String valor;
  final String? nota;

  const LinhaFicha(this.rotulo, this.valor, {super.key, this.nota});

  @override
  Widget build(BuildContext context) {
    if (valor.trim().isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(rotulo, style: AppTheme.display(14, color: AppColors.primary)),
          const SizedBox(height: 2),
          Text(valor, style: theme.textTheme.bodyMedium),
          if (nota != null) ...[
            const SizedBox(height: 4),
            Text(
              nota!,
              style: theme.textTheme.bodySmall?.copyWith(
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Valor numérico grande com legenda, para resumos.
class Marcador extends StatelessWidget {
  final String valor;
  final String legenda;

  const Marcador(this.valor, this.legenda, {super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(valor, style: AppTheme.display(28, color: AppColors.primary)),
        Text(legenda, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

/// Cabeçalho de página: ilustração de capa, título e uma linha de abertura.
class CapaPagina extends StatelessWidget {
  final String imagem;
  final String titulo;
  final String abertura;
  final List<Widget> acoes;

  /// No celular, depois da primeira geração, ficam só o título e as ações:
  /// a ilustração e a abertura empurravam o resultado para fora da tela.
  final bool recolhida;

  const CapaPagina({
    super.key,
    required this.imagem,
    required this.titulo,
    required this.abertura,
    this.acoes = const [],
    this.recolhida = false,
  });

  @override
  Widget build(BuildContext context) {
    final estreito = MediaQuery.sizeOf(context).width < 760;
    if (estreito && recolhida) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo, style: AppTheme.display(26)),
          if (acoes.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(spacing: 10, runSpacing: 10, children: acoes),
          ],
        ],
      );
    }
    final texto = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(titulo, style: AppTheme.display(estreito ? 30 : 38)),
        const SizedBox(height: 8),
        const Fio(largura: 80),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Text(
            abertura,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
          ),
        ),
        if (acoes.isNotEmpty) ...[
          const SizedBox(height: 18),
          Wrap(spacing: 10, runSpacing: 10, children: acoes),
        ],
      ],
    );

    if (estreito) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Ilustracao(imagem, height: 170, fit: BoxFit.cover),
          const SizedBox(height: 16),
          texto,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(flex: 5, child: texto),
        const SizedBox(width: 32),
        Expanded(
          flex: 6,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 300),
            child: Ilustracao(imagem),
          ),
        ),
      ],
    );
  }
}

/// Estado vazio com vinheta e uma frase curta.
class Vazio extends StatelessWidget {
  final String imagem;
  final String texto;
  final Widget? acao;

  const Vazio({
    super.key,
    required this.imagem,
    required this.texto,
    this.acao,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Ilustracao(imagem, width: 180, height: 140),
            const SizedBox(height: 12),
            Text(
              texto,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppColors.textSecondary,
                fontStyle: FontStyle.italic,
              ),
            ),
            if (acao != null) ...[const SizedBox(height: 16), acao!],
          ],
        ),
      ),
    );
  }
}

/// Seletor compacto com rótulo, no estilo do tema.
class Seletor<T> extends StatelessWidget {
  final String rotulo;
  final T valor;
  final List<T> opcoes;
  final String Function(T) nome;
  final ValueChanged<T> aoMudar;

  const Seletor({
    super.key,
    required this.rotulo,
    required this.valor,
    required this.opcoes,
    required this.nome,
    required this.aoMudar,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: valor,
      isExpanded: true,
      decoration: InputDecoration(labelText: rotulo),
      dropdownColor: AppColors.surface,
      style: Theme.of(context).textTheme.bodyMedium,
      items: [
        for (final o in opcoes)
          DropdownMenuItem(value: o, child: Text(nome(o))),
      ],
      // `is T` deixa passar o nulo quando ele é uma das opções.
      onChanged: (v) {
        if (v is T) aoMudar(v);
      },
    );
  }
}

/// Grade responsiva simples: quebra em colunas pela largura disponível.
class Grade extends StatelessWidget {
  final List<Widget> children;
  final double larguraMinima;
  final double espaco;

  const Grade({
    super.key,
    required this.children,
    this.larguraMinima = 320,
    this.espaco = 16,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final colunas = (c.maxWidth / larguraMinima).floor().clamp(1, 4);
        final largura = (c.maxWidth - espaco * (colunas - 1)) / colunas;
        return Wrap(
          spacing: espaco,
          runSpacing: espaco,
          children: [
            for (final w in children) SizedBox(width: largura, child: w),
          ],
        );
      },
    );
  }
}
