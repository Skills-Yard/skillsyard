import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/network/api_exception.dart';
import '../../core/storage/secure_storage_service.dart';
import '../../core/theme/design_text.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/tappable.dart';
import '../course_detail/widgets/design/section_parts.dart';
import 'models/user_profile.dart';
import 'profile_images.dart';
import 'provider/profile_provider.dart';
import 'widgets/profile_avatar.dart';
import 'widgets/sky_page.dart';

/// What "Add Interest" offers.
const _interestOptions = [
  'Data Science',
  'UI/UX',
  'Marketing',
  'Web Development',
  'Programming',
  'Artificial Intelligence',
  'App Development',
  'Game Development',
  'DSA',
  'Cybersecurity',
  'Graphic Design',
  'Video Editing',
];

const _fieldColor = Color(0xFFE7ECF5);

void _say(ScaffoldMessengerState messenger, String message) => messenger
  ..clearSnackBars()
  ..showSnackBar(SnackBar(content: Text(message)));

/// The user's photo, details and interests, to change and save.
class EditProfileScreen extends ConsumerWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final interests = ref.watch(interestsProvider);
    return profile.when(
      // Saving loads the profile again; the form stays as it is meanwhile.
      skipLoadingOnReload: true,
      // Trying again shows the spinner.
      skipLoadingOnRefresh: !profile.hasError,
      data: (profile) => interests.when(
        skipLoadingOnReload: true,
        data: (interests) => _EditProfileForm(profile: profile, interests: interests),
        // Unreadable interests are no reason to keep the user out.
        error: (_, _) => _EditProfileForm(profile: profile, interests: const []),
        loading: () => const SkyPage(
          title: 'Edit Profile',
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
      loading: () => const SkyPage(
        title: 'Edit Profile',
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => SkyPage(
        title: 'Edit Profile',
        child: PageLoadError(
          message: error is ApiException ? error.message : "Your profile couldn't be loaded.",
          onRetry: () => ref.invalidate(profileProvider),
        ),
      ),
    );
  }
}

class _EditProfileForm extends ConsumerStatefulWidget {
  const _EditProfileForm({required this.profile, required this.interests});

  /// Null for a visitor, who sees the design's values and can't save.
  final UserProfile? profile;
  final List<String> interests;

  @override
  ConsumerState<_EditProfileForm> createState() => _EditProfileFormState();
}

class _EditProfileFormState extends ConsumerState<_EditProfileForm> {
  static const _aboutLimit = 120;

  late final _start = widget.profile ?? sampleProfile;
  late final _name = TextEditingController(text: _start.fullName);
  late final _email = TextEditingController(text: _start.email);
  late final _phone = TextEditingController(text: _start.mobile);
  late final _about = TextEditingController(text: _start.bio);
  late final List<String> _interests = [...widget.interests];

  /// The path of a newly picked photo, and its address once uploaded.
  String? _photo;
  String? _photoUrl;
  bool _saving = false;

  @override
  void dispose() {
    for (final field in [_name, _email, _phone, _about]) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final messenger = ScaffoldMessenger.of(context);
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.white,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: context.scale(8)),
            for (final (icon, label, source) in const [
              (Icons.photo_camera_outlined, 'Take a photo', ImageSource.camera),
              (Icons.photo_library_outlined, 'Choose from gallery', ImageSource.gallery),
            ])
              ListTile(
                leading: Icon(icon, color: DesignColors.ink),
                title: Text(label, style: spartan(context, 16, FontWeight.w500)),
                onTap: () => Navigator.of(context).pop(source),
              ),
            SizedBox(height: context.scale(8)),
          ],
        ),
      ),
    );
    if (source == null) return;
    try {
      // Made small here: the backend takes up to 5 MB.
      final file = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (file == null || !mounted) return;
      setState(() {
        _photo = file.path;
        _photoUrl = null;
      });
    } on PlatformException {
      _say(
        messenger,
        source == ImageSource.camera
            ? "The camera couldn't be opened. Please allow it in your phone's settings."
            : "Your photos couldn't be opened. Please allow it in your phone's settings.",
      );
    }
  }

  Future<void> _addInterest() async {
    FocusScope.of(context).unfocus();
    final interest = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      builder: (_) => _InterestSheet(
        options: [
          for (final option in _interestOptions)
            if (!_interests.contains(option)) option,
        ],
      ),
    );
    if (interest != null && mounted) setState(() => _interests.add(interest));
  }

  Future<void> _save() async {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    if (widget.profile == null) return _say(messenger, 'Please sign in to save your profile.');
    if (_name.text.trim().isEmpty) return _say(messenger, 'Please enter your name.');
    final digits = _phone.text.replaceAll(RegExp(r'\D'), '').length;
    if (_phone.text.trim().isNotEmpty && (digits < 10 || digits > 15)) {
      return _say(messenger, 'Please enter a valid phone number.');
    }

    setState(() => _saving = true);
    try {
      final api = ref.read(profileApiProvider);
      final photo = _photo;
      // Kept for a second try, so the photo isn't uploaded twice.
      if (photo != null) _photoUrl ??= await api.uploadPhoto(photo);
      await api.updateProfile(
        _start.copyWith(
          fullName: _name.text,
          mobile: _phone.text,
          bio: _about.text,
          imageUrl: _photoUrl,
        ),
      );
      await SecureStorageService.saveInterests(_interests);
      if (!mounted) return;
      ref.invalidate(profileProvider);
      navigator.pop();
      _say(messenger, 'Profile updated');
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      _say(
        messenger,
        e is ApiException ? e.message : "Your changes couldn't be saved. Please try again.",
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return SkyPage(
      title: 'Edit Profile',
      bottom: PageButton(label: 'Save Changes', busyLabel: _saving ? 'Saving' : null, onTap: _save),
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(s(38), s(28), s(38), s(14)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: _PhotoPicker(profile: widget.profile, picked: _photo, onTap: _pickPhoto),
            ),
            SizedBox(height: s(15)),
            _Field(
              label: 'Full Name',
              icon: const DesignIcon(ProfileImages.fieldUser, width: 14, height: 20),
              controller: _name,
              keyboardType: TextInputType.name,
              capitalization: TextCapitalization.words,
            ),
            SizedBox(height: s(19)),
            _Field(
              label: 'Email',
              icon: const DesignIcon(ProfileImages.fieldMail, width: 18, height: 13),
              controller: _email,
              onLockedTap: () =>
                  _say(ScaffoldMessenger.of(context), "Your email can't be changed here."),
            ),
            SizedBox(height: s(19)),
            _Field(
              label: 'Phone',
              icon: const DesignIcon(ProfileImages.fieldPhone, width: 14, height: 17),
              controller: _phone,
              keyboardType: TextInputType.phone,
              formatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+() -]'))],
            ),
            SizedBox(height: s(19)),
            _Field(
              label: 'About Me',
              icon: const DesignIcon(ProfileImages.pencil, width: 17, color: DesignColors.muted),
              controller: _about,
              limit: _aboutLimit,
              capitalization: TextCapitalization.sentences,
            ),
            SizedBox(height: s(17)),
            _InterestsCard(
              interests: _interests,
              onRemove: (interest) => setState(() => _interests.remove(interest)),
              onAdd: _addInterest,
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoPicker extends StatelessWidget {
  const _PhotoPicker({required this.profile, required this.picked, required this.onTap});

  final UserProfile? profile;
  final String? picked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Tappable(
      onTap: onTap,
      label: 'Change photo',
      child: SizedBox(
        width: s(136),
        height: s(136),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            ProfileAvatar(profile: profile, size: 136, picked: picked),
            Positioned(
              left: s(101),
              top: s(84),
              child: Container(
                width: s(40),
                height: s(40),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: const Color(0x2E3B5BDB), blurRadius: s(4))],
                ),
                child: const DesignIcon(ProfileImages.camera, width: 22, height: 19),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A label over a grey box with an icon and the text. With a [limit] the box
/// is the tall one, and counts the letters.
class _Field extends StatefulWidget {
  const _Field({
    required this.label,
    required this.icon,
    required this.controller,
    this.keyboardType,
    this.capitalization = TextCapitalization.none,
    this.formatters,
    this.limit,
    this.onLockedTap,
  });

  final String label;
  final Widget icon;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final TextCapitalization capitalization;
  final List<TextInputFormatter>? formatters;
  final int? limit;

  /// Set on a field that can't be changed: what a tap on it does.
  final VoidCallback? onLockedTap;

  @override
  State<_Field> createState() => _FieldState();
}

class _FieldState extends State<_Field> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    final limit = widget.limit;
    final locked = widget.onLockedTap != null;

    Widget input = TextField(
      controller: widget.controller,
      focusNode: _focus,
      readOnly: locked,
      canRequestFocus: !locked,
      onTap: widget.onLockedTap,
      keyboardType: limit != null ? TextInputType.multiline : widget.keyboardType,
      textCapitalization: widget.capitalization,
      inputFormatters: [
        ...?widget.formatters,
        if (limit != null) LengthLimitingTextInputFormatter(limit),
      ],
      minLines: limit == null ? 1 : 3,
      maxLines: limit == null ? 1 : 5,
      cursorColor: DesignColors.green,
      style: spartan(context, 16, FontWeight.w500, color: DesignColors.muted),
      decoration: const InputDecoration(
        isCollapsed: true,
        // The box has its own; the app's theme would add 16 px above and below.
        contentPadding: EdgeInsets.zero,
        filled: false,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
      ),
    );
    input = Semantics(label: widget.label, child: input);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(child: Text(widget.label, style: spartan(context, 16, FontWeight.w500))),
        SizedBox(height: s(5)),
        GestureDetector(
          // The whole box, not just its text.
          onTap: widget.onLockedTap ?? _focus.requestFocus,
          behavior: HitTestBehavior.opaque,
          child: Container(
            constraints: BoxConstraints(minHeight: s(limit == null ? 36 : 95)),
            padding: EdgeInsets.fromLTRB(s(12), s(limit == null ? 8 : 10), s(11), s(8)),
            decoration: BoxDecoration(
              color: _fieldColor,
              borderRadius: BorderRadius.circular(s(12)),
            ),
            child: limit == null
                ? Row(
                    children: [
                      _icon(s),
                      Expanded(child: input),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _icon(s),
                          Expanded(child: input),
                        ],
                      ),
                      SizedBox(height: s(6)),
                      ValueListenableBuilder(
                        valueListenable: widget.controller,
                        builder: (context, value, _) => Text(
                          '${value.text.characters.length}/$limit',
                          style: spartan(
                            context,
                            12,
                            FontWeight.w400,
                            color: const Color(0xFFBDBDBD),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _icon(double Function(double) s) => SizedBox(
    width: s(32),
    height: s(20),
    child: Padding(
      padding: EdgeInsets.only(right: s(12)),
      child: OverflowBox(
        maxWidth: s(20),
        child: Center(child: widget.icon),
      ),
    ),
  );
}

class _InterestsCard extends StatelessWidget {
  const _InterestsCard({required this.interests, required this.onRemove, required this.onAdd});

  final List<String> interests;
  final ValueChanged<String> onRemove;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Container(
      padding: EdgeInsets.fromLTRB(s(14), s(12), s(12), s(13)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(s(12)),
        boxShadow: [BoxShadow(color: const Color(0x1F8FA5D6), blurRadius: s(4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text('Interest', style: spartan(context, 16, FontWeight.w500)),
          ),
          SizedBox(height: s(5)),
          Wrap(
            spacing: s(12),
            runSpacing: s(10),
            children: [
              for (final interest in interests)
                Tappable(
                  onTap: () => onRemove(interest),
                  label: 'Remove $interest',
                  child: ExcludeSemantics(
                    child: _Pill(
                      label: interest,
                      color: const Color(0xFFE9EEF8),
                      trailing: Icons.close_rounded,
                    ),
                  ),
                ),
            ],
          ),
          if (interests.isNotEmpty) SizedBox(height: s(10)),
          if (interests.length < _interestOptions.length)
            Tappable(
              onTap: onAdd,
              child: const _Pill(label: 'Add Interest', leading: Icons.add_rounded),
            ),
        ],
      ),
    );
  }
}

/// A 26 px pill, with a grey outline when it has no [color].
class _Pill extends StatelessWidget {
  const _Pill({required this.label, this.color, this.leading, this.trailing});

  final String label;
  final Color? color;
  final IconData? leading;
  final IconData? trailing;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Container(
      constraints: BoxConstraints(minHeight: s(26)),
      padding: EdgeInsets.symmetric(horizontal: s(12)),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(s(13)),
        border: color == null ? Border.all(color: DesignColors.faint) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[
            Icon(leading, size: s(14), color: DesignColors.ink),
            SizedBox(width: s(3)),
          ],
          Flexible(child: Text(label, style: spartan(context, 12, FontWeight.w500))),
          if (trailing != null) ...[
            SizedBox(width: s(3)),
            Icon(trailing, size: s(14), color: DesignColors.ink),
          ],
        ],
      ),
    );
  }
}

class _InterestSheet extends StatelessWidget {
  const _InterestSheet({required this.options});

  final List<String> options;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(s(20)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Add an interest', style: spartan(context, 20, FontWeight.w600)),
            SizedBox(height: s(16)),
            Wrap(
              spacing: s(10),
              runSpacing: s(12),
              children: [
                for (final option in options)
                  Tappable(
                    onTap: () => Navigator.of(context).pop(option),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: s(14), vertical: s(11)),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE9EEF8),
                        borderRadius: BorderRadius.circular(s(20)),
                      ),
                      child: Text(option, style: spartan(context, 15, FontWeight.w500)),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
