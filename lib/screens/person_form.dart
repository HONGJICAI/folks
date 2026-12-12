import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../data/repository.dart';
import '../kinship/kin_text.dart';
import '../kinship/kinship.dart';
import '../kinship/relative_candidates.dart';
import '../l10n/l10n.dart';
import '../models/person.dart';
import '../storage/photo_store.dart';
import '../settings_controller.dart';
import '../theme/app_theme.dart';
import '../util/lunar_birthday.dart';
import '../widgets/avatar.dart';
import '../widgets/family_tiles.dart';
import '../widgets/tag_suggestions.dart';

/// 成员表单：新增或编辑。
/// - 新增：传 [group]（从哪个 Tab 进来，决定默认勾「家人」还是「圈子」）。
/// - 编辑：传 [existing]。
/// 返回 true 表示已保存（调用方据此刷新）。
class PersonFormPage extends StatefulWidget {
  const PersonFormPage(
      {super.key,
      this.group,
      this.existing,
      this.parentOf,
      this.parentIsFather,
      this.forcedGender,
      this.showRelations = true})
      : assert(group != null || existing != null || parentOf != null,
            '需 group / existing / parentOf 之一');

  final PersonGroup? group;
  final Person? existing;

  /// 以"父/母角色"新建此人时锁定的性别（父=男、母=女）。设置后性别选择器禁用。
  final Gender? forcedGender;

  /// 从某人详情页「添加子女」时传入：新成员的家长，分组跟随 ta。
  final Person? parentOf;

  /// 家长是父(true)还是母(false)。省略则按家长性别推断（女=母，否则父）。
  final bool? parentIsFather;

  /// 是否显示关系下拉。从"添加关系→新建"进来时关掉，避免在新建页里再设关系（套娃）。
  final bool showRelations;

  /// 新建时默认勾哪个：家人的孩子是家人，朋友的孩子记在圈子里。
  PersonGroup get startGroup => switch (parentOf) {
        final p? => p.inFamily ? PersonGroup.family : PersonGroup.circle,
        null => group ?? PersonGroup.family,
      };
  bool get isEditing => existing != null;
  bool get isAddingChild => existing == null && parentOf != null;

  @override
  State<PersonFormPage> createState() => _PersonFormPageState();
}

class _PersonFormPageState extends State<PersonFormPage> {
  late final FolksRepository _repo;
  final _formKey = GlobalKey<FormState>();

  final _name = TextEditingController(); // 显示名（必填）
  final _realName = TextEditingController(); // 真名（选填）
  final _appellation = TextEditingController();

  /// 编辑已有成员时，相对"我"自动推算出的称呼（作为称呼栏的提示；手填才覆盖）。
  Kinship? _autoKin; // 文字在 build 里按界面语言出（initState 里拿不到 locale）
  final _tags = TextEditingController();
  final _memo = TextEditingController();

  Gender _gender = Gender.unknown;
  int? _birthYear;
  int? _birthMonth;
  int? _birthDay;
  bool _remindBirthday = true;
  bool _remindLunarBirthday = true;
  List<Anniversary> _anniversaries = [];
  String? _photoPath;

  /// 刚选还没存进 App 的头像（保存时压缩存好，[_photoPath] 换成库里的路径）。
  XFile? _pendingAvatar;

  // 家族关系（可选）
  int? _fatherId;
  int? _motherId;
  int? _spouseId;

  /// 子女：父/母指向这个人的成员。新建时先记下，保存拿到 id 后再挂上去；
  /// 编辑时和 [_initialChildIds] 比对，只改动有变化的孩子。
  List<int> _childIds = [];
  Set<int> _initialChildIds = const {};
  List<Person> _others = const []; // 除自己以外的所有人

  /// 其他人是否已加载。家人小块要靠它把 id 显示成名字，加载完再显示。
  bool _membersLoaded = false;
  List<String> _tagSuggestions = const [];
  bool _dirty = false;
  bool _genderError = false; // 未选性别时保存触发的校验红字

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  /// 「家人」「圈子」两个开关（至少一个）。
  late bool _inFamily;
  late bool _inCircle;

  /// 若正在编辑的人已被他人引用为父/母，则其性别被角色锁定（父=男、母=女），
  /// 不可改。新建中的人不锁。依赖已加载的 [_others]。
  Gender? get _lockedGender {
    if (widget.forcedGender != null) return widget.forcedGender; // 以父/母角色新建
    final id = widget.existing?.id;
    if (id == null) return null;
    for (final m in _others) {
      if (m.fatherId == id) return Gender.male;
      if (m.motherId == id) return Gender.female;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _repo = context.read<FolksRepository>();

    final e = widget.existing;
    _inFamily = e?.inFamily ?? widget.startGroup == PersonGroup.family;
    _inCircle = e?.inCircle ?? widget.startGroup == PersonGroup.circle;
    if (e != null) {
      _name.text = e.name;
      _realName.text = e.realName ?? '';
      _appellation.text = e.customAppellation ?? '';
      final dialect = readKinDialect(context);
      _repo.getAllPersons().then((all) {
        final self = all.where((p) => p.isSelf).firstOrNull;
        if (self == null || self.id == e.id || !mounted) return;
        setState(() =>
            _autoKin = kinshipBetween(self.id, e.id, all, dialect: dialect));
      });
      _tags.text = e.tags.join(' ');
      _memo.text = e.memo ?? '';
      _gender = e.gender;
      if (e.birthDate != null) {
        _birthYear = e.birthDate!.year;
        if (e.birthPrecision != BirthPrecision.year) {
          _birthMonth = e.birthDate!.month;
        }
        if (e.birthPrecision == BirthPrecision.full) {
          _birthDay = e.birthDate!.day;
        }
      }
      _remindBirthday = e.remindBirthday;
      _remindLunarBirthday = e.remindLunarBirthday;
      _anniversaries = List.of(e.anniversaries);
      _photoPath = e.photoPath;
      _fatherId = e.fatherId;
      _motherId = e.motherId;
      _spouseId = e.spouseId;
    } else {
      _remindLunarBirthday = readLunarByDefault(context);
    }

    // 「添加子女」：预设父/母链接。显式 parentIsFather 优先，否则按家长性别推断。
    final parent = widget.parentOf;
    if (parent != null) {
      final isFather = widget.parentIsFather ?? (parent.gender != Gender.female);
      if (isFather) {
        _fatherId = parent.id;
      } else {
        _motherId = parent.id;
      }
    }

    // 加载所有人：关系可能跨分组（朋友的配偶恰好是表姐），显示要能找到；
    // 挑人时再限定同一分组（见 _pickFrom）。
    _repo.getAllPersons().then((list) {
      if (mounted) {
        // 编辑时把自己从关系候选里排除（不能做自己的父母/配偶）。
        setState(() {
          _others =
              list.where((p) => p.id != widget.existing?.id).toList();
          final id = widget.existing?.id;
          if (id != null) {
            _childIds = [
              for (final m in _others)
                if (m.fatherId == id || m.motherId == id) m.id,
            ];
            _initialChildIds = _childIds.toSet();
          }
          _membersLoaded = true;
        });
      }
    });
    _repo.getAllTags().then((tags) {
      if (mounted) setState(() => _tagSuggestions = tags);
    });

    // 文本改动标记为"有未保存修改"（在预填之后再挂监听，避免初始化误标）。
    for (final c in [
      _name,
      _realName,
      _appellation,
      _tags,
      _memo
    ]) {
      c.addListener(_markDirty);
    }
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _realName,
      _appellation,
      _tags,
      _memo
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  static String _fmtDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _addAnniversary() async {
    final labelCtrl = TextEditingController();
    DateTime? date;
    final result = await showDialog<Anniversary>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(ctx.l10n.addAnniversary),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: labelCtrl,
                decoration:
                    InputDecoration(hintText: ctx.l10n.anniversaryLabelHint),
              ),
              const SizedBox(height: Dim.gap),
              OutlinedButton.icon(
                icon: const Icon(Icons.calendar_today, size: 18),
                label: Text(date == null ? ctx.l10n.fieldOccurDate : _fmtDate(date!)),
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: ctx,
                    initialDate: date ?? DateTime(2000),
                    firstDate: DateTime(1900),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) setLocal(() => date = picked);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(ctx.l10n.actionCancel)),
            FilledButton(
              onPressed: () {
                if (labelCtrl.text.trim().isEmpty || date == null) return;
                Navigator.pop(ctx,
                    Anniversary(label: labelCtrl.text.trim(), date: date!));
              },
              child: Text(ctx.l10n.actionAdd),
            ),
          ],
        ),
      ),
    );
    labelCtrl.dispose();
    if (result != null) {
      setState(() {
        _anniversaries = [..._anniversaries, result];
        _dirty = true;
      });
    }
  }

  Future<void> _pickAvatar() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _photoPath = picked.path;
        _pendingAvatar = picked;
        _dirty = true;
      });
    }
  }

  static int _daysIn(int year, int month) => DateTime(year, month + 1, 0).day;

  /// 生日：年(必填) + 月(可选) + 日(可选)。填到哪算到哪，精度自动判定。
  // ── 家人小块：父 / 母 / 配偶 / 子女。只从已有家人里挑，改动随「保存」一起写入 ──

  /// 「家人」「圈子」：两个删不掉的标签，至少选一个。
  Widget _buildLists(AppLocalizations t) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 6),
          child: Text(t.fieldLists,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: muted)),
        ),
        Wrap(spacing: 8, children: [
          FilterChip(
            label: Text(t.listFamily),
            selected: _inFamily,
            onSelected: _setFamily,
          ),
          FilterChip(
            label: Text(t.listCircle),
            selected: _inCircle,
            onSelected: (on) {
              if (!on && !_inFamily) return _needOne();
              setState(() {
                _inCircle = on;
                _dirty = true;
              });
            },
          ),
        ]),
      ],
    );
  }

  void _needOne() => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(context.l10n.listNeedOne)));

  /// 取消「家人」：还和家人连着的（父 / 母 / 配偶 / 子女）先警告，确认后在表单里解除。
  Future<void> _setFamily(bool on) async {
    if (!on && !_inCircle) return _needOne();
    if (!on) {
      final byId = {for (final m in _others) m.id: m};
      bool family(int? id) => byId[id]?.inFamily ?? false;
      final linked = [
        for (final id in [_fatherId, _motherId, _spouseId, ..._childIds])
          if (family(id)) byId[id]!,
      ];
      if (linked.isNotEmpty) {
        final t = context.l10n;
        final name = _name.text.trim().isEmpty ? '?' : _name.text.trim();
        final ok = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(t.dropFamilyTitle),
            content: Text(t.dropFamilyBody(
                name, linked.map((p) => p.displayName).join('、'))),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text(t.actionCancel)),
              FilledButton(
                  style: FilledButton.styleFrom(
                      backgroundColor: Theme.of(ctx).colorScheme.error),
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(t.dropFamilyConfirm)),
            ],
          ),
        );
        if (ok != true || !mounted) return;
        setState(() {
          if (family(_fatherId)) _fatherId = null;
          if (family(_motherId)) _motherId = null;
          if (family(_spouseId)) _spouseId = null;
          _childIds = [for (final c in _childIds) if (!family(c)) c];
        });
      }
    }
    setState(() {
      _inFamily = on;
      _dirty = true;
    });
  }

  Widget _buildRelations(AppLocalizations t) {
    final byId = {for (final m in _others) m.id: m};
    final slots = <(String, int?, _Slot)>[
      (t.relationFather, _fatherId, _Slot.father),
      (t.relationMother, _motherId, _Slot.mother),
      (t.relationSpouse, _spouseId, _Slot.spouse),
    ];
    // 年份已知且未满 18 不显示「+ 子女」（与详情页同一道软门槛）；未知照常显示。
    final canAddChild =
        _birthYear == null || DateTime.now().year - _birthYear! >= 18;
    return FamilyTileGrid(tiles: [
      for (final (label, id, slot) in slots)
        if (byId[id] case final p?)
          FamilyTile(
            name: p.displayName,
            relation: label,
            onTap: () => _relationMenu(p, label, slot: slot),
          )
        else
          FamilyAddTile(label: label, onTap: () => _pickSlot(slot)),
      for (final id in _childIds)
        if (byId[id] case final c?)
          FamilyTile(
            name: c.displayName,
            relation: childRelationLabel(context, c),
            onTap: () => _relationMenu(c, childRelationLabel(context, c)),
          ),
      if (canAddChild || _childIds.isNotEmpty)
        FamilyAddTile(label: t.sectionChildren, onTap: _pickChild),
    ]);
  }

  /// 点已填的小块：换成别人 / 解除（不提供"查看"，免得跳走丢了正在填的内容）。
  /// [slot] 为空表示子女：可以有多个，只能解除。
  Future<void> _relationMenu(Person other, String label, {_Slot? slot}) async {
    final name = _name.text.trim();
    final action = await showModalBottomSheet<FamilyMenuAction>(
      context: context,
      builder: (ctx) => FamilyMenuSheet(
        name: other.displayName,
        subtitle: name.isEmpty ? label : ctx.l10n.relationOf(name, label),
        canView: false,
        canReplace: slot != null,
      ),
    );
    if (!mounted || action == null) return;
    switch (action) {
      case FamilyMenuAction.replace:
        await _pickSlot(slot!);
      case FamilyMenuAction.unlink:
        if (slot != null) {
          _setSlot(slot, null);
        } else {
          setState(() {
            _childIds.remove(other.id);
            _dirty = true;
          });
        }
      case FamilyMenuAction.view:
        break;
    }
  }

  /// 表单当前填的样子（还没存）：挑亲人时按它算谁不能选、谁该推荐。
  Person get _draft => Person(
        id: widget.existing?.id ?? -1,
        name: _name.text,
        inFamily: _inFamily,
        inCircle: _inCircle,
        gender: _lockedGender ?? _gender,
        birthDate: _birthYear == null
            ? null
            : DateTime(_birthYear!, _birthMonth ?? 1, _birthDay ?? 1),
        birthPrecision: _birthDay != null
            ? BirthPrecision.full
            : (_birthMonth != null
                ? BirthPrecision.yearMonth
                : BirthPrecision.year),
        fatherId: _fatherId,
        motherId: _motherId,
        spouseId: _spouseId,
      );

  /// 谁都能挑（朋友成了配偶）；同在家人 / 圈子里的排前面（见 relativeCandidates）。
  Future<int?> _pickFrom(
      RelativeSlot slot, List<RelativeCandidate> candidates) async {
    final pick = await showModalBottomSheet<Object>(
      context: context,
      isScrollControlled: true,
      builder: (_) =>
          RelativePickerSheet(slot: slot, candidates: candidates),
    );
    return pick is int && mounted ? pick : null;
  }

  Future<void> _pickSlot(_Slot slot) async {
    final kind = switch (slot) {
      _Slot.father => RelativeSlot.father,
      _Slot.mother => RelativeSlot.mother,
      _Slot.spouse => RelativeSlot.spouse,
    };
    // 换人时，现在占着这个位置的那位也能重新选回来。
    final draft = switch (slot) {
      _Slot.father => _draft.copyWith(fatherId: null),
      _Slot.mother => _draft.copyWith(motherId: null),
      _Slot.spouse => _draft.copyWith(spouseId: null),
    };
    final id = await _pickFrom(
        kind,
        relativeCandidates(
            anchor: draft,
            slot: kind,
            all: _others,
            pendingChildren: _childIds.toSet()));
    if (id != null) _setSlot(slot, id);
  }

  Future<void> _pickChild() async {
    final gender = _draft.gender;
    final id = await _pickFrom(
        RelativeSlot.child,
        relativeCandidates(
          anchor: _draft,
          slot: RelativeSlot.child,
          all: _others,
          parentIsFather: gender == Gender.unknown ? null : gender == Gender.male,
          exclude: _childIds.toSet(), // 已经挑过的
        ));
    if (id != null) {
      setState(() {
        _childIds.add(id);
        _dirty = true;
      });
    }
  }

  void _setSlot(_Slot slot, int? id) {
    setState(() {
      switch (slot) {
        case _Slot.father:
          _fatherId = id;
        case _Slot.mother:
          _motherId = id;
        case _Slot.spouse:
          _spouseId = id;
      }
      _dirty = true;
    });
  }

  Widget _buildBirthday(AppLocalizations t) {
    final nowYear = DateTime.now().year;
    final maxDay = (_birthYear != null && _birthMonth != null)
        ? _daysIn(_birthYear!, _birthMonth!)
        : 31;
    final dayShown = (_birthDay != null && _birthDay! > maxDay) ? null : _birthDay;

    DropdownMenuItem<int?> none() =>
        const DropdownMenuItem<int?>(value: null, child: Text('—'));

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 3,
          child: DropdownButtonFormField<int?>(
            initialValue: _birthYear,
            isExpanded: true,
            decoration: InputDecoration(
                labelText: t.labelYear, border: const OutlineInputBorder()),
            items: [
              none(),
              for (var y = nowYear; y >= 1900; y--)
                DropdownMenuItem(value: y, child: Text('$y')),
            ],
            onChanged: (v) => setState(() {
              _dirty = true;
              _birthYear = v;
              if (v == null) {
                _birthMonth = null;
                _birthDay = null;
              }
            }),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 2,
          child: DropdownButtonFormField<int?>(
            initialValue: _birthMonth,
            isExpanded: true,
            decoration: InputDecoration(
                labelText: t.labelMonth, border: const OutlineInputBorder()),
            items: [
              none(),
              for (var m = 1; m <= 12; m++)
                DropdownMenuItem(value: m, child: Text('$m')),
            ],
            onChanged: _birthYear == null
                ? null
                : (v) => setState(() {
                      _dirty = true;
                      _birthMonth = v;
                      if (v == null ||
                          (_birthDay != null &&
                              _birthDay! > _daysIn(_birthYear!, v))) {
                        _birthDay = null;
                      }
                    }),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 2,
          child: DropdownButtonFormField<int?>(
            initialValue: dayShown,
            isExpanded: true,
            decoration: InputDecoration(
                labelText: t.labelDay, border: const OutlineInputBorder()),
            items: [
              none(),
              for (var d = 1; d <= maxDay; d++)
                DropdownMenuItem(value: d, child: Text('$d')),
            ],
            onChanged: _birthMonth == null
                ? null
                : (v) => setState(() {
                      _birthDay = v;
                      _dirty = true;
                    }),
          ),
        ),
      ],
    );
  }

  /// 子女的增删：去掉的孩子清掉指向这个人的父/母；新加的按这个人的性别挂到父或母，
  /// 并把配偶补到孩子另一侧的空位（见 linkChild）。
  Future<void> _saveChildren(int id, {required bool isFather}) async {
    final removed = _initialChildIds.difference(_childIds.toSet());
    if (removed.isNotEmpty) {
      final byId = {for (final p in await _repo.getAllPersons()) p.id: p};
      for (final cid in removed) {
        final c = byId[cid];
        if (c == null) continue;
        await _repo.updatePerson(c.copyWith(
          fatherId: c.fatherId == id ? null : c.fatherId,
          motherId: c.motherId == id ? null : c.motherId,
        ));
      }
    }
    for (final cid in _childIds) {
      if (_initialChildIds.contains(cid)) continue;
      await _repo.linkChild(id, cid, parentIsFather: isFather);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    // 性别必选（角色锁定的视为已定）。
    final effGender = _lockedGender ?? _gender;
    if (effGender == Gender.unknown) {
      setState(() => _genderError = true);
      return;
    }

    final avatar = _pendingAvatar;
    if (avatar != null && _photoPath == avatar.path) {
      _photoPath = await PhotoStore.saveAvatar(avatar);
      _pendingAvatar = null;
    }

    final tags = _tags.text
        .split(RegExp(r'[,，;；\s]+'))
        .where((e) => e.isNotEmpty)
        .toList();

    String? nn(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim();

    final oldSpouse = widget.existing?.spouseId;

    // 由 年/月/日 推出生日与精度（填到哪算到哪；无年=无生日）。
    DateTime? bd;
    var bp = BirthPrecision.full;
    if (_birthYear != null) {
      bd = DateTime(_birthYear!, _birthMonth ?? 1, _birthDay ?? 1);
      bp = _birthDay != null
          ? BirthPrecision.full
          : (_birthMonth != null
              ? BirthPrecision.yearMonth
              : BirthPrecision.year);
    }

    // 直接用构造器（而非 copyWith），以便把清空的关系字段真正置回 null。
    // 配偶字段先沿用旧值，改动统一交给 setSpouse/clearSpouse 双向处理（见下）。
    final person = Person(
      id: widget.existing?.id ?? 0, // 新增时 addPerson 赋真实 id
      name: _name.text.trim(),
      realName: nn(_realName),
      gender: effGender, // 必选，且角色锁定优先（仓库也会强制收敛）
      birthDate: bd,
      birthPrecision: bp,
      remindBirthday: _remindBirthday,
      remindLunarBirthday: _remindLunarBirthday,
      anniversaries: _anniversaries,
      customAppellation: nn(_appellation),
      memo: nn(_memo),
      // 先按原样存：取消「家人」要等关系都解除了再改（见最后），
      // 否则还连着家人时会被自动加回来。
      inFamily: _inFamily || (widget.existing?.inFamily ?? false),
      inCircle: _inCircle,
      fatherId: _fatherId,
      motherId: _motherId,
      spouseId: oldSpouse,
      marriedIn: widget.existing?.marriedIn ?? false,
      isSelf: widget.existing?.isSelf ?? false, // "我"固定，新增的人都不是
      photoPath: _photoPath,
      tags: tags,
    );

    final Person saved;
    if (widget.isEditing) {
      await _repo.updatePerson(person);
      saved = person;
    } else {
      saved = await _repo.addPerson(person);
    }
    // 配偶有变更时才动它：设置（双向 + 解除旧配偶）或清空。
    if (widget.showRelations && _spouseId != oldSpouse) {
      if (_spouseId == null) {
        await _repo.clearSpouse(saved.id);
      } else {
        await _repo.setSpouse(saved.id, _spouseId!);
      }
    }
    if (widget.showRelations) {
      await _saveChildren(saved.id, isFather: effGender == Gender.male);
    }
    // 同时填了父亲和母亲、且双方都未婚配时，自动把这对父母关联为配偶。
    await _repo.linkCoParentsIfUnset(saved.id);
    // 取消了「家人」：和家人的关系上面已经解除，现在才改。
    var result = await _repo.getPerson(saved.id) ?? saved;
    if (result.inFamily && !_inFamily) {
      result = result.copyWith(inFamily: false);
      await _repo.updatePerson(result);
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.toastSaved)),
      );
      Navigator.of(context).pop(result); // 返回创建/更新后的 Person
    }
  }

  /// 返回 true 表示可以离开（无改动或用户确认放弃）。
  Future<bool> _confirmDiscard() async {
    if (!_dirty) return true;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.l10n.discardTitle),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(ctx.l10n.actionCancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(ctx.l10n.actionDiscard)),
        ],
      ),
    );
    return ok ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final autoKin = _autoKin;
    final autoTitle =
        autoKin == null ? null : kinTitle(autoKin, watchKinLang(context));

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final discard = await _confirmDiscard();
        if (discard && context.mounted) Navigator.pop(context);
      },
      child: Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing
            ? t.editProfile
            : widget.isAddingChild
                ? t.addChild
                : (widget.startGroup == PersonGroup.family
                    ? t.addFamilyMember
                    : t.addFriend)),
        actions: [
          TextButton(onPressed: _save, child: Text(t.actionSave)),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(Dim.pad),
          children: [
            Center(
              child: GestureDetector(
                onTap: _pickAvatar,
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Avatar(
                      name: _name.text.isEmpty ? '?' : _name.text,
                      photoPath: _photoPath,
                      radius: 44,
                    ),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt,
                          size: 16, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: Dim.pad),
            TextFormField(
              controller: _name,
              decoration: InputDecoration(
                  labelText: t.fieldDisplayName,
                  helperMaxLines: 2,
                  border: const OutlineInputBorder()),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? t.validateName : null,
            ),
            const SizedBox(height: Dim.gap),
            TextFormField(
              controller: _realName,
              decoration: InputDecoration(
                  labelText: t.fieldRealName,
                  border: const OutlineInputBorder()),
            ),
            const SizedBox(height: Dim.gap),
            Builder(builder: (context) {
              final locked = _lockedGender;
              final eff = locked ?? _gender;
              final scheme = Theme.of(context).colorScheme;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 6),
                    child: Text(t.fieldGender,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: scheme.onSurfaceVariant)),
                  ),
                  SegmentedButton<Gender>(
                    // 性别必选：去掉"未知"项；未选时空着，逼用户选。
                    emptySelectionAllowed: true,
                    segments: [
                      ButtonSegment(
                          value: Gender.male, label: Text(t.genderMale)),
                      ButtonSegment(
                          value: Gender.female, label: Text(t.genderFemale)),
                    ],
                    // 角色锁定时强制显示锁定值并禁用；未知则显示为空。
                    selected: eff == Gender.unknown ? {} : {eff},
                    onSelectionChanged: locked != null
                        ? null
                        : (s) => setState(() {
                              if (s.isNotEmpty) _gender = s.first;
                              _dirty = true;
                              _genderError = false;
                            }),
                  ),
                  if (locked != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(t.genderLockedByParentRole,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant)),
                    )
                  else if (_genderError)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(t.genderRequired,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: scheme.error)),
                    ),
                ],
              );
            }),
            const SizedBox(height: Dim.gap),
            _buildBirthday(t),
            if (_birthYear != null &&
                _birthMonth != null &&
                _birthDay != null)
            ...[
              // 农历按公历自动推算，不用另填；两个生日都提醒，用不上的关掉即可。
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: const Icon(Icons.notifications_outlined),
                title: Text(t.remindSolarBirthday),
                value: _remindBirthday,
                onChanged: (v) => setState(() {
                  _remindBirthday = v;
                  _dirty = true;
                }),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: const Icon(Icons.nightlight_outlined),
                title: Text(t.remindLunarBirthday),
                subtitle: Text(t.lunarDate(lunarText(context,
                    toLunar(DateTime(_birthYear!, _birthMonth!, _birthDay!))))),
                value: _remindLunarBirthday,
                onChanged: (v) => setState(() {
                  _remindLunarBirthday = v;
                  _dirty = true;
                }),
              ),
            ],
            const SizedBox(height: Dim.gap),
            TextFormField(
              controller: _appellation,
              decoration: InputDecoration(
                  labelText: t.fieldAppellation,
                  // 灰字显示推算结果；留空即用推算值，填了才覆盖（仅"我"的视角）。
                  hintText: autoTitle,
                  helperText: autoTitle != null
                      ? t.appellationAuto(autoTitle)
                      : t.appellationHelp,
                  helperMaxLines: 2,
                  border: const OutlineInputBorder()),
            ),
            const SizedBox(height: Dim.gap),
            // 家人小块：从"添加关系→新建"进来时隐藏，避免套娃。
            if (widget.showRelations && _membersLoaded) ...[
              _buildRelations(t),
              const SizedBox(height: Dim.gap),
            ],
            _buildLists(t),
            const SizedBox(height: Dim.gap),
            ...[
              TextFormField(
                controller: _tags,
                decoration: InputDecoration(
                  labelText: t.fieldTags,
                  hintText: t.fieldTagsHint,
                  border: const OutlineInputBorder(),
                ),
              ),
              TagSuggestions(
                all: _tagSuggestions,
                controller: _tags,
                onChanged: () => setState(() {}),
              ),
              const SizedBox(height: Dim.gap),
            ],
            Row(
              children: [
                Text(t.sectionAnniversaries,
                    style: Theme.of(context).textTheme.titleMedium),
                const Spacer(),
                TextButton.icon(
                  onPressed: _addAnniversary,
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(t.addAnniversary),
                ),
              ],
            ),
            for (var i = 0; i < _anniversaries.length; i++)
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: const Icon(Icons.event_outlined, size: 18),
                title: Text(_anniversaries[i].label),
                subtitle: Text(_fmtDate(_anniversaries[i].date)),
                trailing: IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () => setState(() {
                    _anniversaries = [..._anniversaries]..removeAt(i);
                    _dirty = true;
                  }),
                ),
              ),
            const SizedBox(height: Dim.gap),
            TextFormField(
              controller: _memo,
              maxLines: 3,
              decoration: InputDecoration(
                  labelText: t.fieldMemo, border: const OutlineInputBorder()),
            ),
          ],
        ),
      ),
      ),
    );
  }
}

enum _Slot { father, mother, spouse }
