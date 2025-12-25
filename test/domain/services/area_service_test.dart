import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:app/data/models/config/event_config.dart';
import 'package:app/data/models/enums/event_type.dart';
import 'package:app/data/models/state/area_state.dart';
import 'package:app/data/models/state/node_state.dart';
import 'package:app/domain/services/area_service.dart';

void main() {
  group('AreaService', () {
    late AreaService areaService;
    late List<EventConfig> testEventPool;

    setUp(() {
      areaService = AreaService(Random(42));
      testEventPool = [
        _createEvent('combat_1', EventType.combat, weight: 3),
        _createEvent('shop_1', EventType.shop, weight: 1),
        _createEvent('rest_1', EventType.rest, weight: 2),
      ];
    });

    group('generateArea', () {
      test('creates 8 nodes', () {
        final area = areaService.generateArea(eventPool: testEventPool);

        expect(area.nodes.length, equals(8));
      });

      test('nodes have correct positions', () {
        final area = areaService.generateArea(eventPool: testEventPool);

        for (var i = 0; i < 8; i++) {
          expect(area.nodes[i].position, equals(i));
        }
      });

      test('starting node (0) is revealed', () {
        final area = areaService.generateArea(eventPool: testEventPool);

        expect(area.nodes[0].isRevealed, isTrue);
        expect(area.revealedNodes.contains(0), isTrue);
      });

      test('other nodes are not revealed initially', () {
        final area = areaService.generateArea(eventPool: testEventPool);

        for (var i = 1; i < 8; i++) {
          expect(area.nodes[i].isRevealed, isFalse);
        }
      });

      test('starting node is visited', () {
        final area = areaService.generateArea(eventPool: testEventPool);

        expect(area.visitedNodes.contains(0), isTrue);
      });

      test('places boss at position 7 when requested', () {
        final poolWithBoss = [
          ...testEventPool,
          _createEvent('boss_1', EventType.boss, weight: 0),
        ];

        final area = areaService.generateArea(
          eventPool: poolWithBoss,
          includeBoss: true,
          bossEventId: 'boss_1',
        );

        expect(area.nodes[7].eventId, equals('boss_1'));
        expect(area.nodes[7].eventType, equals(EventType.boss));
      });
    });

    group('getValidMoves', () {
      test('from position 0 can move to 1 and 3', () {
        final moves = areaService.getValidMoves(0);

        expect(moves, containsAll([1, 3]));
        expect(moves.length, equals(2));
      });

      test('from position 1 can move to 2 and 4', () {
        final moves = areaService.getValidMoves(1);

        expect(moves, containsAll([2, 4]));
        expect(moves.length, equals(2));
      });

      test('from position 2 can only move to 5 (right edge)', () {
        final moves = areaService.getValidMoves(2);

        expect(moves, contains(5));
        expect(moves.length, equals(1));
      });

      test('from position 6 can only move to 7 (bottom edge)', () {
        final moves = areaService.getValidMoves(6);

        expect(moves, contains(7));
        expect(moves.length, equals(1));
      });

      test('from position 5 can move to 8 (exit)', () {
        final moves = areaService.getValidMoves(5);

        expect(moves, contains(8));
      });

      test('from position 7 can move to 8 (exit)', () {
        final moves = areaService.getValidMoves(7);

        expect(moves, contains(8));
      });

      test('from exit (8) returns empty set', () {
        final moves = areaService.getValidMoves(8);

        expect(moves, isEmpty);
      });

      test('invalid position returns empty set', () {
        expect(areaService.getValidMoves(-1), isEmpty);
        expect(areaService.getValidMoves(10), isEmpty);
      });
    });

    group('isExit', () {
      test('returns true for position 8', () {
        expect(areaService.isExit(8), isTrue);
      });

      test('returns false for other positions', () {
        for (var i = 0; i < 8; i++) {
          expect(areaService.isExit(i), isFalse);
        }
      });
    });

    group('canMoveTo', () {
      test('can move to adjacent valid position', () {
        final area = areaService.generateArea(eventPool: testEventPool);

        expect(areaService.canMoveTo(area, 0, 1), isTrue);
        expect(areaService.canMoveTo(area, 0, 3), isTrue);
      });

      test('cannot move backwards', () {
        final area = areaService.generateArea(eventPool: testEventPool);

        expect(areaService.canMoveTo(area, 1, 0), isFalse);
        expect(areaService.canMoveTo(area, 3, 0), isFalse);
      });

      test('cannot move diagonally', () {
        final area = areaService.generateArea(eventPool: testEventPool);

        expect(areaService.canMoveTo(area, 0, 4), isFalse);
      });

      test('cannot move to non-adjacent position', () {
        final area = areaService.generateArea(eventPool: testEventPool);

        expect(areaService.canMoveTo(area, 0, 5), isFalse);
        expect(areaService.canMoveTo(area, 0, 8), isFalse);
      });
    });

    group('moveToNode', () {
      test('updates visited nodes', () {
        final area = areaService.generateArea(eventPool: testEventPool);
        final newArea = areaService.moveToNode(area, 0, 1);

        expect(newArea.visitedNodes, containsAll([0, 1]));
      });
    });

    group('resolveNode', () {
      test('marks node as resolved', () {
        final area = areaService.generateArea(eventPool: testEventPool);
        final resolved = areaService.resolveNode(area, 0);

        expect(resolved.nodes[0].isResolved, isTrue);
      });

      test('other nodes remain unresolved', () {
        final area = areaService.generateArea(eventPool: testEventPool);
        final resolved = areaService.resolveNode(area, 0);

        for (var i = 1; i < 8; i++) {
          expect(resolved.nodes[i].isResolved, isFalse);
        }
      });
    });

    group('revealAdjacentNodesWithState', () {
      test('reveals adjacent nodes', () {
        final area = areaService.generateArea(eventPool: testEventPool);
        final revealed = areaService.revealAdjacentNodesWithState(area, 0);

        expect(revealed.nodes[1].isRevealed, isTrue);
        expect(revealed.nodes[3].isRevealed, isTrue);
      });
    });
  });
}

EventConfig _createEvent(String id, EventType type, {int weight = 1}) {
  return EventConfig(
    id: id,
    rawType: type.id,
    name: id,
    imageKey: 'test',
    weight: weight,
  );
}
