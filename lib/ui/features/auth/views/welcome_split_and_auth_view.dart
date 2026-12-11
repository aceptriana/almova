import 'package:flutter/material.dart';
import '../../../../domain/models/almova_models.dart';
import '../../../core/theme/almova_theme.dart';
import '../../../core/widgets/almova_logo.dart';
import '../../shell/view_models/almova_view_model.dart';

/// Alias untuk kompatibilitas jika ada referensi lama ke WelcomeSplitView.
class WelcomeSplitView extends StatelessWidget {
  const WelcomeSplitView({
    super.key,
    required this.viewModel,
  });

  final AlmovaViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return AuthLoginRegisterView(viewModel: viewModel);
  }
}

/// Halaman Masuk (Login) & Daftar Akun (Register) ALMOVA — Ride Beyond.
///
/// Dirancang persis mengikuti referensi desain:
/// - Menggunakan logo resmi `almova.png` di bagian atas disertai teks **ALMOVA** & *Ride Beyond.*
/// - **Mode Login ("Selamat Datang")**:
///   - Header ilustrasi siluet gedung pencakar langit Jakarta & sedan eksekutif hitam berlampu LED
///   - Input kapsul gelap (`Email atau Nomor Telepon`, `Password`)
///   - Checkbox `Ingat saya` & tombol `Lupa password?`
///   - Tombol kapsul emas `Masuk ->`
///   - Pembatas `atau masuk dengan` + 3 tombol sosial/telepon (`G`, `Apple`, `Phone`) + akses cepat DemoPenumpang/Driver
///   - Tautan bawah `Belum punya akun? Daftar sekarang`
/// - **Mode Register ("Daftar Akun")**:
///   - Tombol kembali melingkar `<` di kiri atas & latar aksen diagonal emas gelap
///   - Toggle kapsul peran: `Penumpang` (emas aktif) vs `Driver` (outline gelap)
///   - Input kapsul gelap (`Nama Lengkap`, `Email atau Nomor Telepon`, `Password`, `Konfirmasi Password`)
///   - Checkbox `Saya setuju dengan Syarat & Ketentuan dan Kebijakan Privasi`
///   - Tombol kapsul emas `Daftar ->`
///   - Tautan bawah `Sudah punya akun? Masuk di sini`
class AuthLoginRegisterView extends StatefulWidget {
  const AuthLoginRegisterView({
    super.key,
    required this.viewModel,
  });

  final AlmovaViewModel viewModel;

  @override
  State<AuthLoginRegisterView> createState() => _AuthLoginRegisterViewState();
}

class _AuthLoginRegisterViewState extends State<AuthLoginRegisterView> {
  late final TextEditingController _nameController;
  late final TextEditingController _contactController;
  late final TextEditingController _passwordController;
  late final TextEditingController _confirmPasswordController;

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _rememberMe = true;
  bool _agreeTerms = true;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _contactController = TextEditingController();
    _passwordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
    _prefillDemoCredentials(widget.viewModel.selectedAuthRole);
  }

  void _prefillDemoCredentials(AlmovaRole role) {
    if (!widget.viewModel.isRegisterMode) {
      _contactController.text =
          role.isDriver ? 'driver@almova.id' : 'customer@almova.id';
      _passwordController.text = 'password123';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _showToast(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor:
            isError ? AlmovaColors.roseDanger : AlmovaColors.midnightNavy,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: isError
                ? Colors.white24
                : AlmovaColors.champagneGold.withValues(alpha: 0.5),
          ),
        ),
        content: Text(
          message,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  void _handleSubmit() {
    final vm = widget.viewModel;
    if (vm.isRegisterMode) {
      if (!_agreeTerms) {
        _showToast(
          'Harap centang persetujuan Syarat & Ketentuan terlebih dahulu.',
        );
        return;
      }
      if (_passwordController.text != _confirmPasswordController.text) {
        _showToast('Konfirmasi password tidak cocok.');
        return;
      }
      final err = vm.register(
        fullName: _nameController.text,
        email: _contactController.text,
        phone: _contactController.text,
        password: _passwordController.text,
      );
      if (err != null) _showToast(err);
    } else {
      final err = vm.login(
        email: _contactController.text,
        password: _passwordController.text,
      );
      if (err != null) _showToast(err);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final isRegister = vm.isRegisterMode;

    return Scaffold(
      backgroundColor: const Color(0xFF060B11),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            child: isRegister
                ? _buildRegisterScreen(context, vm)
                : _buildLoginScreen(context, vm),
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // 1. HALAMAN LOGIN ("Selamat Datang" - Layar Kiri Referensi)
  // ===========================================================================
  Widget _buildLoginScreen(BuildContext context, AlmovaViewModel vm) {
    final role = vm.selectedAuthRole;

    return Stack(
      key: const ValueKey('login_screen'),
      children: [
        // Gambar Background Mobil Resmi C:\ACEP\almova\background.png
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 440,
          child: Image.asset(
            'background.png',
            fit: BoxFit.cover,
            alignment: const Alignment(0, 0.25),
            filterQuality: FilterQuality.high,
          ),
        ),

        // Gradasi halus di bagian atas agar logo ALMOVA tetap kontras & jelas
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 185,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF060B11).withValues(alpha: 0.78),
                  const Color(0xFF060B11).withValues(alpha: 0.35),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),

        // Gradasi transisi halus dari jalan raya mobil ke bagian form bawah
        Positioned(
          top: 310,
          left: 0,
          right: 0,
          height: 135,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  const Color(0xFF060B11).withValues(alpha: 0.88),
                  const Color(0xFF060B11),
                ],
              ),
            ),
          ),
        ),

        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(26, 16, 26, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Logo Resmi C:\ACEP\almova\almova.png + Teks ALMOVA & Ride Beyond.
                const Center(
                  child: Column(
                    children: [
                      AlmovaBrandLogo(
                        size: 112,
                        withContainer: false,
                      ),
                      SizedBox(height: 6),
                      Text(
                        'ALMOVA',
                        style: TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 5.5,
                          color: Colors.white,
                          height: 1.05,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Ride Beyond.',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.8,
                          color: AlmovaColors.champagneGold,
                        ),
                      ),
                    ],
                  ),
                ),

                // Ruang untuk menampilkan visual Sedan Eksekutif & Gedung Jakarta
                const SizedBox(height: 148),

                // Judul "Selamat Datang"
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Selamat Datang',
                            style: TextStyle(
                              fontSize: 27,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: -0.3,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Masuk untuk melanjutkan perjalanan\nbersama ALMOVA',
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.4,
                              color: Color(0xFFCBD5E1),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Pill kecil pengingat/pengganti cepat Penumpang vs Driver
                    _CompactRoleSwitchPill(
                      currentRole: role,
                      onRoleChanged: (newRole) {
                        vm.setAuthRole(newRole);
                        _prefillDemoCredentials(newRole);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Input 1: Email atau Nomor Telepon
                _DarkCapsuleField(
                  controller: _contactController,
                  hintText: 'Email atau Nomor Telepon',
                  prefixIcon: Icons.mail_outline_rounded,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 12),

                // Input 2: Password
                _DarkCapsuleField(
                  controller: _passwordController,
                  hintText: 'Password',
                  prefixIcon: Icons.lock_outline_rounded,
                  obscureText: _obscurePassword,
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 19,
                      color: const Color(0xFF94A3B8),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Baris "Ingat saya" & "Lupa password?"
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: () {
                        setState(() {
                          _rememberMe = !_rememberMe;
                        });
                      },
                      borderRadius: BorderRadius.circular(6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _DarkCheckBox(checked: _rememberMe),
                          const SizedBox(width: 8),
                          const Text(
                            'Ingat saya',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFFCBD5E1),
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        _showToast(
                          'Untuk akun demo gunakan password: password123',
                          isError: false,
                        );
                      },
                      child: const Text(
                        'Lupa password?',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AlmovaColors.champagneGold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Tombol Kapsul Emas: "Masuk ->"
                _GoldCapsuleActionButton(
                  label: 'Masuk',
                  onPressed: _handleSubmit,
                ),
                const SizedBox(height: 20),

                // Divider "atau masuk dengan"
                Row(
                  children: [
                    Expanded(
                      child: Divider(
                        color: Colors.white.withValues(alpha: 0.12),
                        thickness: 1,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        'atau masuk dengan',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Divider(
                        color: Colors.white.withValues(alpha: 0.12),
                        thickness: 1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // 3 Tombol Kapsul Sosial (Google, Apple, Nomor HP) sesuai gambar
                Row(
                  children: [
                    Expanded(
                      child: _SocialAuthButton(
                        onTap: () => vm.quickLoginWithDemoAccount(
                          AlmovaRole.customer,
                        ),
                        child: const _GoogleGIcon(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SocialAuthButton(
                        onTap: () => vm.quickLoginWithDemoAccount(
                          AlmovaRole.customer,
                        ),
                        child: const Icon(
                          Icons.apple_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SocialAuthButton(
                        onTap: () => vm.quickLoginWithDemoAccount(
                          AlmovaRole.driver,
                        ),
                        child: const Icon(
                          Icons.smartphone_rounded,
                          color: Colors.white,
                          size: 21,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                // Tautan Bawah: "Belum punya akun? Daftar sekarang"
                Center(
                  child: GestureDetector(
                    onTap: () {
                      vm.toggleAuthMode(true);
                      _contactController.clear();
                      _passwordController.clear();
                      _confirmPasswordController.clear();
                    },
                    child: RichText(
                      text: const TextSpan(
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Color(0xFFCBD5E1),
                        ),
                        children: [
                          TextSpan(text: 'Belum punya akun? '),
                          TextSpan(
                            text: 'Daftar sekarang',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AlmovaColors.champagneGold,
                              decoration: TextDecoration.underline,
                              decorationColor: AlmovaColors.champagneGold,
                            ),
                          ),
                        ],
                      ),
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

  // ===========================================================================
  // 2. HALAMAN DAFTAR AKUN ("Daftar Akun" - Layar Kanan Referensi)
  // ===========================================================================
  Widget _buildRegisterScreen(BuildContext context, AlmovaViewModel vm) {
    final role = vm.selectedAuthRole;
    final isDriver = role.isDriver;

    return Stack(
      key: const ValueKey('register_screen'),
      children: [
        // Latar Belakang Gelap Beraksen Pita Emas Diagonal (Persis Layar Kanan Referensi)
        const Positioned.fill(
          child: CustomPaint(
            painter: _RegisterAbstractLuxuryPainter(),
          ),
        ),

        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(26, 14, 26, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Atas: Tombol Back Melingkar di Kiri + Logo ALMOVA di Tengah
                Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    Align(
                      alignment: Alignment.topLeft,
                      child: InkWell(
                        onTap: () {
                          vm.toggleAuthMode(false);
                          _prefillDemoCredentials(vm.selectedAuthRole);
                        },
                        borderRadius: BorderRadius.circular(22),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFF111A24),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.12),
                            ),
                          ),
                          child: const Icon(
                            Icons.chevron_left_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Column(
                        children: [
                          AlmovaBrandLogo(
                            size: 106,
                            withContainer: false,
                          ),
                          SizedBox(height: 6),
                          Text(
                            'ALMOVA',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 5.2,
                              color: Colors.white,
                              height: 1.05,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Ride Beyond.',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.8,
                              color: AlmovaColors.champagneGold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // Judul "Daftar Akun"
                const Text(
                  'Daftar Akun',
                  style: TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Bergabung dengan ALMOVA\nuntuk pengalaman perjalanan terbaik',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: Color(0xFFCBD5E1),
                  ),
                ),
                const SizedBox(height: 20),

                // Toggle Peran: [ Penumpang ] vs [ Driver ] (Persis Layar Kanan Referensi)
                Row(
                  children: [
                    Expanded(
                      child: _RegisterRolePillButton(
                        label: 'Penumpang',
                        icon: Icons.person_rounded,
                        selected: !isDriver,
                        onTap: () => vm.setAuthRole(AlmovaRole.customer),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _RegisterRolePillButton(
                        label: 'Driver',
                        icon: Icons.sports_motorsports_rounded,
                        selected: isDriver,
                        onTap: () => vm.setAuthRole(AlmovaRole.driver),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Input 1: Nama Lengkap
                _DarkCapsuleField(
                  controller: _nameController,
                  hintText: 'Nama Lengkap',
                  prefixIcon: Icons.person_rounded,
                ),
                const SizedBox(height: 12),

                // Input 2: Email atau Nomor Telepon
                _DarkCapsuleField(
                  controller: _contactController,
                  hintText: 'Email atau Nomor Telepon',
                  prefixIcon: Icons.mail_outline_rounded,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 12),

                // Input 3: Password
                _DarkCapsuleField(
                  controller: _passwordController,
                  hintText: 'Password',
                  prefixIcon: Icons.lock_outline_rounded,
                  obscureText: _obscurePassword,
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 19,
                      color: const Color(0xFF94A3B8),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Input 4: Konfirmasi Password
                _DarkCapsuleField(
                  controller: _confirmPasswordController,
                  hintText: 'Konfirmasi Password',
                  prefixIcon: Icons.lock_outline_rounded,
                  obscureText: _obscureConfirmPassword,
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        _obscureConfirmPassword = !_obscureConfirmPassword;
                      });
                    },
                    icon: Icon(
                      _obscureConfirmPassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 19,
                      color: const Color(0xFF94A3B8),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Checkbox Syarat & Ketentuan dan Kebijakan Privasi
                InkWell(
                  onTap: () {
                    setState(() {
                      _agreeTerms = !_agreeTerms;
                    });
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: _DarkCheckBox(checked: _agreeTerms),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: RichText(
                          text: const TextSpan(
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.4,
                              color: Color(0xFFCBD5E1),
                            ),
                            children: [
                              TextSpan(text: 'Saya setuju dengan\n'),
                              TextSpan(
                                text: 'Syarat & Ketentuan',
                                style: TextStyle(
                                  color: AlmovaColors.champagneGold,
                                  fontWeight: FontWeight.w600,
                                  decoration: TextDecoration.underline,
                                  decorationColor: AlmovaColors.champagneGold,
                                ),
                              ),
                              TextSpan(text: ' dan '),
                              TextSpan(
                                text: 'Kebijakan Privasi',
                                style: TextStyle(
                                  color: AlmovaColors.champagneGold,
                                  fontWeight: FontWeight.w600,
                                  decoration: TextDecoration.underline,
                                  decorationColor: AlmovaColors.champagneGold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Tombol Kapsul Emas: "Daftar ->"
                _GoldCapsuleActionButton(
                  label: 'Daftar',
                  onPressed: _handleSubmit,
                ),
                const SizedBox(height: 22),

                // Tautan Bawah: "Sudah punya akun? Masuk di sini"
                Center(
                  child: GestureDetector(
                    onTap: () {
                      vm.toggleAuthMode(false);
                      _prefillDemoCredentials(vm.selectedAuthRole);
                    },
                    child: RichText(
                      text: const TextSpan(
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Color(0xFFCBD5E1),
                        ),
                        children: [
                          TextSpan(text: 'Sudah punya akun? '),
                          TextSpan(
                            text: 'Masuk di sini',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AlmovaColors.champagneGold,
                              decoration: TextDecoration.underline,
                              decorationColor: AlmovaColors.champagneGold,
                            ),
                          ),
                        ],
                      ),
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
}

/// Pill kecil di halaman Login untuk beralih cepat antara akun Penumpang & Driver.
class _CompactRoleSwitchPill extends StatelessWidget {
  const _CompactRoleSwitchPill({
    required this.currentRole,
    required this.onRoleChanged,
  });

  final AlmovaRole currentRole;
  final ValueChanged<AlmovaRole> onRoleChanged;

  @override
  Widget build(BuildContext context) {
    final isDriver = currentRole.isDriver;
    return InkWell(
      onTap: () => onRoleChanged(
        isDriver ? AlmovaRole.customer : AlmovaRole.driver,
      ),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF101923),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AlmovaColors.champagneGold.withValues(alpha: 0.45),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isDriver
                  ? Icons.sports_motorsports_rounded
                  : Icons.person_rounded,
              size: 13,
              color: AlmovaColors.champagneGold,
            ),
            const SizedBox(width: 5),
            Text(
              isDriver ? 'Mode: Driver' : 'Mode: Penumpang',
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: AlmovaColors.champagneGold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tombol Pill Pemilih Peran di Halaman Daftar (`Penumpang` vs `Driver`).
class _RegisterRolePillButton extends StatelessWidget {
  const _RegisterRolePillButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(26),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 46,
        decoration: BoxDecoration(
          gradient: selected ? AlmovaColors.goldGradient : null,
          color: selected ? null : const Color(0xFF0E1620),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(
            color: selected
                ? AlmovaColors.champagneGold
                : Colors.white.withValues(alpha: 0.14),
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AlmovaColors.champagneGold.withValues(alpha: 0.22),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? AlmovaColors.obsidianBlack : Colors.white,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: selected ? AlmovaColors.obsidianBlack : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Input Field Kapsul Gelap Ber-ikon (`Email atau Nomor Telepon`, `Password`, dll).
class _DarkCapsuleField extends StatelessWidget {
  const _DarkCapsuleField({
    required this.controller,
    required this.hintText,
    required this.prefixIcon,
    this.obscureText = false,
    this.suffixIcon,
    this.keyboardType,
  });

  final TextEditingController controller;
  final String hintText;
  final IconData prefixIcon;
  final bool obscureText;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: const Color(0xFF101822).withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.13),
          width: 1.1,
        ),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          filled: false,
          hintText: hintText,
          hintStyle: const TextStyle(
            color: Color(0xFF94A3B8),
            fontSize: 13,
            fontWeight: FontWeight.w400,
          ),
          prefixIcon: Icon(
            prefixIcon,
            size: 19,
            color: const Color(0xFFCBD5E1),
          ),
          suffixIcon: suffixIcon,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 15,
          ),
        ),
      ),
    );
  }
}

/// Checkbox Kotak Gelap Bertepi Halus.
class _DarkCheckBox extends StatelessWidget {
  const _DarkCheckBox({required this.checked});

  final bool checked;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: checked
            ? AlmovaColors.champagneGold
            : const Color(0xFF101822),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(
          color: checked
              ? AlmovaColors.champagneGold
              : Colors.white.withValues(alpha: 0.35),
          width: 1.2,
        ),
      ),
      child: checked
          ? const Icon(
              Icons.check_rounded,
              size: 13,
              color: AlmovaColors.obsidianBlack,
            )
          : null,
    );
  }
}

/// Tombol Kapsul Utama Champagne Gold (`Masuk ->` / `Daftar ->`).
class _GoldCapsuleActionButton extends StatelessWidget {
  const _GoldCapsuleActionButton({
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Color(0xFFE5C478),
              Color(0xFFD6B06A),
              Color(0xFFC49A4E),
            ],
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: AlmovaColors.champagneGold.withValues(alpha: 0.28),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            foregroundColor: AlmovaColors.obsidianBlack,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AlmovaColors.obsidianBlack,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.arrow_forward_rounded,
                size: 19,
                color: AlmovaColors.obsidianBlack,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tombol Kapsul Sosial (`G`, `Apple`, `Phone`).
class _SocialAuthButton extends StatelessWidget {
  const _SocialAuthButton({
    required this.child,
    required this.onTap,
  });

  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        height: 46,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFF0E151F),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.12),
          ),
        ),
        child: child,
      ),
    );
  }
}

/// Ikon Huruf 'G' Berwarna Google.
class _GoogleGIcon extends StatelessWidget {
  const _GoogleGIcon();

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFEA4335),
          Color(0xFFFBBC05),
          Color(0xFF34A853),
          Color(0xFF4285F4),
        ],
      ).createShader(bounds),
      child: const Text(
        'G',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w900,
          color: Colors.white,
        ),
      ),
    );
  }
}

/// Painter Latar Belakang Halaman Daftar Akun:
/// Menggambar latar belakang obsidian navy gelap dengan aksen pita/garis diagonal
/// Champagne Gold di sudut kanan atas dan kanan bawah (Persis Layar Kanan Referensi).
class _RegisterAbstractLuxuryPainter extends CustomPainter {
  const _RegisterAbstractLuxuryPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    // Latar Dasar Midnight Navy -> Obsidian Black
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF081019),
            Color(0xFF060B11),
            Color(0xFF04070B),
          ],
        ).createShader(rect),
    );

    // Pita Emas Diagonal di Kanan Atas
    final ribbonPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [
          const Color(0xFFD6B06A).withValues(alpha: 0.22),
          const Color(0xFFD6B06A).withValues(alpha: 0.04),
          Colors.transparent,
        ],
      ).createShader(rect)
      ..style = PaintingStyle.fill;

    final topRibbon = Path()
      ..moveTo(w * 0.65, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h * 0.36)
      ..lineTo(0, h * 0.62)
      ..lineTo(0, h * 0.48)
      ..close();
    canvas.drawPath(topRibbon, ribbonPaint);

    // Garis Aksen Emas Tipis Kanan Atas & Kanan Bawah
    final goldLinePaint = Paint()
      ..color = const Color(0xFFD6B06A).withValues(alpha: 0.28)
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(w * 0.78, h * 0.18),
      Offset(w * 1.05, h * 0.04),
      goldLinePaint,
    );
    canvas.drawLine(
      Offset(w * 0.62, h * 0.98),
      Offset(w * 1.05, h * 0.86),
      goldLinePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
