/// The tiragens documented in the deck manual, encoded so the reading engine
/// never invents a layout or a position meaning.
library;

/// One slot in a spread: what the card landing here answers.
class SpreadPosition {
  const SpreadPosition({
    required this.label,
    required this.meaning,
    this.isSynthesis = false,
  });

  final String label;
  final String meaning;

  /// True for the Mandala Cigana's fifth slot, which the manual derives
  /// arithmetically from the other four instead of drawing it.
  final bool isSynthesis;
}

class Spread {
  const Spread({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.positions,
    this.columns = 3,
  });

  final String id;
  final String name;
  final String subtitle;
  final List<SpreadPosition> positions;

  /// Preferred column count when laying the spread out on a grid.
  final int columns;

  int get length => positions.length;

  /// How many cards must actually be drawn from the deck.
  ///
  /// A synthesis slot is computed, not drawn, so it does not consume a card.
  int get drawCount => positions.where((p) => !p.isSynthesis).length;

  int? get synthesisIndex {
    for (var i = 0; i < positions.length; i++) {
      if (positions[i].isSynthesis) return i;
    }
    return null;
  }
}

/// Jogada do Destino — three cards, left to right.
const jogadaDoDestino = Spread(
  id: 'destino',
  name: 'Jogada do Destino',
  subtitle: 'Passado, presente e futuro',
  columns: 3,
  positions: [
    SpreadPosition(
      label: 'Passado',
      meaning:
          'Situações do passado que estejam relacionadas à pergunta feita '
          'para o jogo.',
    ),
    SpreadPosition(
      label: 'Presente',
      meaning:
          'Momento presente, fatores que interferem, aquilo que é favorável '
          'à pergunta.',
    ),
    SpreadPosition(
      label: 'Futuro',
      meaning: 'O que revela o futuro e as influências contrárias.',
    ),
  ],
);

/// Mandala Cigana — four drawn cards plus the arithmetic Síntese.
const mandalaCigana = Spread(
  id: 'mandala',
  name: 'Mandala Cigana',
  subtitle: 'Aconselhamento básico, com Síntese calculada',
  columns: 2,
  positions: [
    SpreadPosition(
      label: 'Tese',
      meaning:
          'Corresponde à questão formulada, resumo da leitura, e carta da '
          'síntese.',
    ),
    SpreadPosition(
      label: 'Antítese',
      meaning:
          'Complementa a primeira. O que está interferindo na resolução, e a '
          'carta das influências externas do problema.',
    ),
    SpreadPosition(
      label: 'Caminho',
      meaning:
          'Mostra as facilidades e obstáculos que encontraremos para '
          'solucionar o assunto da pergunta. Pessoas ou fatos que estão '
          'atrapalhando.',
    ),
    SpreadPosition(
      label: 'Resultado',
      meaning:
          'O resultado que só ocorrerá após havermos superado o caminho. '
          'Fatos ou pessoas a favor, que podem ajudar.',
    ),
    SpreadPosition(
      label: 'Síntese',
      isSynthesis: true,
      meaning:
          'Representa quem fez a pergunta e a atitude a ser tomada. Obtida '
          'pela soma dos valores numéricos das outras quatro cartas, reduzida '
          'quando passa de 36.',
    ),
  ],
);

/// Jogada das Sete Cartas.
const seteCartas = Spread(
  id: 'sete',
  name: 'Jogada das Sete Cartas',
  subtitle: 'Visão do consulente e do seu mundo pessoal',
  columns: 3,
  positions: [
    SpreadPosition(
      label: 'O Consulente',
      meaning:
          'Seu momento atual e aquilo que está buscando elucidar na leitura.',
    ),
    SpreadPosition(
      label: 'Passado Recente',
      meaning:
          'Acontecimentos ou pessoas que vêm afetando o consulente e '
          'influenciando o momento presente.',
    ),
    SpreadPosition(
      label: 'Futuro Próximo',
      meaning:
          'As possibilidades e probabilidades de ocorrências no futuro '
          'imediato, planejadas ou não pelo consulente.',
    ),
    SpreadPosition(
      label: 'Relações Íntimas',
      meaning: 'O casamento, cônjuge, filhos, parentes e amigos próximos.',
    ),
    SpreadPosition(
      label: 'Plano Material',
      meaning:
          'O trabalho, negócios, dinheiro, propriedades, sociedades '
          'profissionais, finanças.',
    ),
    SpreadPosition(
      label: 'Infância',
      meaning:
          'A figura parental forte, os irmãos, o ambiente de criação. Fala das '
          'fundações da personalidade e do mundo secreto.',
    ),
    SpreadPosition(
      label: 'Psiquismo',
      meaning:
          'As emoções e sentimentos presentes, as condições atuais do '
          'inconsciente, o grau de espiritualidade. Também indica a saúde.',
    ),
  ],
);

/// Cruz Céltica — ten cards.
const cruzCeltica = Spread(
  id: 'celtica',
  name: 'Cruz Céltica',
  subtitle: 'Dez ângulos de uma mesma questão',
  columns: 2,
  positions: [
    SpreadPosition(
      label: 'O Presente',
      meaning:
          'A situação, a questão essencial, central; a atmosfera que o '
          'consulente está vivendo.',
    ),
    SpreadPosition(
      label: 'Futuro Imediato',
      meaning:
          'A questão secundária, que pode ter função oposta ou de reforço. Os '
          'obstáculos e as dificuldades da situação.',
    ),
    SpreadPosition(
      label: 'Destino',
      meaning:
          'As metas, aspirações e ideais do consulente. O que ele poderá '
          'realizar de melhor dentro das circunstâncias.',
    ),
    SpreadPosition(
      label: 'Passado',
      meaning:
          'As raízes, as bases do passado distante. As causas remotas que '
          'determinaram a condição presente.',
    ),
    SpreadPosition(
      label: 'Passado Recente',
      meaning:
          'Acontecimentos que acabaram de ocorrer ou estão ainda ocorrendo.',
    ),
    SpreadPosition(
      label: 'Influências que Chegam',
      meaning:
          'As influências que tendem a se manifestar no futuro imediato. Uma '
          'influência que se aproxima ou um fator não resolvido.',
    ),
    SpreadPosition(
      label: 'Consulente',
      meaning:
          'Como o consulente é, como poderia ser, como se apresenta e como se '
          'vê. O retrato fiel do consulente.',
    ),
    SpreadPosition(
      label: 'Influências Externas',
      meaning:
          'A influência do ambiente e o ponto de vista de outras pessoas. A '
          'imagem que o consulente está passando.',
    ),
    SpreadPosition(
      label: 'Conselho',
      meaning:
          'O melhor caminho a ser adotado pelo consulente. O que lhe '
          'corresponde realizar ou tentar.',
    ),
    SpreadPosition(
      label: 'Resultado Final',
      meaning:
          'A síntese, o desfecho, o que se pode esperar se o consulente fizer '
          'o que foi aconselhado.',
    ),
  ],
);

/// Mandala Astrológica — twelve houses plus a central synthesis.
const mandalaAstrologica = Spread(
  id: 'astrologica',
  name: 'Mandala Astrológica',
  subtitle: 'As doze casas, mais um conselho central',
  columns: 3,
  positions: [
    SpreadPosition(
      label: 'Casa 1 — Eu Sou',
      meaning:
          'A personalidade e o temperamento; a aparência, a vitalidade e a '
          'constituição física. Áries.',
    ),
    SpreadPosition(
      label: 'Casa 2 — Eu Tenho',
      meaning:
          'O dinheiro e os bens adquiridos pelo trabalho; ganhos e perdas '
          'financeiras; o modo de obter segurança emocional. Touro.',
    ),
    SpreadPosition(
      label: 'Casa 3 — Eu Penso',
      meaning:
          'Ambiente, dia a dia, comunicação, escritos, estudos, pequenas '
          'viagens, trocas e comércio, os vizinhos. Gêmeos.',
    ),
    SpreadPosition(
      label: 'Casa 4 — Estou Protegido',
      meaning:
          'A família, o lar, o passado, a infância, os bens imobiliários, as '
          'raízes e a hereditariedade. Câncer.',
    ),
    SpreadPosition(
      label: 'Casa 5 — Eu Crio',
      meaning:
          'A criatividade, os prazeres, os romances, os filhos e o que se põe '
          'no mundo. Leão.',
    ),
    SpreadPosition(
      label: 'Casa 6 — Eu Sirvo',
      meaning:
          'O trabalho cotidiano, a rotina, a saúde do corpo e os hábitos. '
          'Virgem.',
    ),
    SpreadPosition(
      label: 'Casa 7 — Eu Me Uno',
      meaning:
          'As parcerias, o casamento, os contratos e os adversários '
          'declarados. Libra.',
    ),
    SpreadPosition(
      label: 'Casa 8 — Eu Transformo',
      meaning:
          'As crises e transformações, o que é partilhado, heranças, o oculto '
          'e o fim de ciclos. Escorpião.',
    ),
    SpreadPosition(
      label: 'Casa 9 — Eu Compreendo',
      meaning:
          'As viagens longas, a filosofia, a fé, os estudos superiores e o '
          'estrangeiro. Sagitário.',
    ),
    SpreadPosition(
      label: 'Casa 10 — Eu Realizo',
      meaning:
          'A carreira, a vocação, o reconhecimento público e a autoridade. '
          'Capricórnio.',
    ),
    SpreadPosition(
      label: 'Casa 11 — Eu Partilho',
      meaning:
          'Os amigos, os grupos, os projetos coletivos e as esperanças. '
          'Aquário.',
    ),
    SpreadPosition(
      label: 'Casa 12 — Eu Me Recolho',
      meaning:
          'O inconsciente, o que está oculto, as provações silenciosas e a '
          'entrega. Peixes.',
    ),
    SpreadPosition(
      label: 'Centro — Conselho',
      meaning:
          'A carta colocada no centro da roda, como síntese ou conselho para '
          'o momento.',
    ),
  ],
);

const allSpreads = <Spread>[
  jogadaDoDestino,
  mandalaCigana,
  seteCartas,
  cruzCeltica,
  mandalaAstrologica,
];

Spread? spreadById(String id) {
  for (final spread in allSpreads) {
    if (spread.id == id) return spread;
  }
  return null;
}
