import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_giapha/models/member.dart';
import 'package:flutter_application_giapha/models/member_relationship.dart';
import 'package:flutter_application_giapha/widgets/member_card.dart';

void main() {
  Member createTestMember({
    String fullName = 'Nguyễn Văn A',
    int birthYear = 1990,
    int? deathYear,
    String occupation = 'Kỹ sư',
    MemberRelationship relationship = MemberRelationship.con,
  }) {
    return Member(
      id: '1',
      fullName: fullName,
      birthYear: birthYear,
      deathYear: deathYear,
      gender: 'Nam',
      occupation: occupation,
      relationship: relationship,
      imagePath: '',
      notes: '',
    );
  }

  testWidgets('MemberCard hiển thị tên và thông tin', (tester) async {
    final member = createTestMember(fullName: 'Trần Thị B', birthYear: 1985);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MemberCard(member: member),
        ),
      ),
    );

    expect(find.text('Trần Thị B'), findsOneWidget);
    expect(find.textContaining('1985'), findsOneWidget);
    expect(find.text('Kỹ sư'), findsOneWidget);
  });

  testWidgets('MemberCard gọi onTap khi tap', (tester) async {
    var tapped = false;
    final member = createTestMember();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MemberCard(
            member: member,
            onTap: () => tapped = true,
          ),
        ),
      ),
    );

    await tester.tap(find.byType(MemberCard));
    await tester.pump();

    expect(tapped, isTrue);
  });

  testWidgets('MemberCard hiển thị năm mất khi có', (tester) async {
    final member = createTestMember(birthYear: 1950, deathYear: 2020);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MemberCard(member: member),
        ),
      ),
    );

    expect(find.textContaining('1950'), findsOneWidget);
    expect(find.textContaining('2020'), findsOneWidget);
  });
}
