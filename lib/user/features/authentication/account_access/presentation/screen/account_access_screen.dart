import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:email_validator/email_validator.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';
import 'package:shopping/user/core/text_form_fields/unique_phone_form_field/country_picker/cubit/countries.dart';
import 'package:shopping/user/core/text_form_fields/unique_phone_form_field/country_picker/cubit/helpers.dart';
import 'package:shopping/user/core/text_form_fields/unique_phone_form_field/country_picker/presentation/widgets/custom_country_picker_button.dart';
import 'package:shopping/user/core/utils/international_phone_number.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_cubit.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_states.dart';

class AccountAccessScreen extends StatefulWidget {
  const AccountAccessScreen({super.key});

  @override
  State<AccountAccessScreen> createState() => AccountAccessScreenState();
}

class AccountAccessScreenState extends State<AccountAccessScreen> {
  final GlobalKey<FormState> emailFormKey = GlobalKey<FormState>();
  final GlobalKey<FormFieldState<String>> emailFieldKey =
      GlobalKey<FormFieldState<String>>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  bool isPhoneMode = false;
  bool isCreatingAccount = false;
  bool isPasswordVisible = false;
  String selectedCountryKey = 'EG';
  String selectedCountryCallingCode = '20';
  String? phoneError;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  Future<void> submitEmail() async {
    if (emailFormKey.currentState?.validate() != true) return;
    final AccountAccessCubit cubit = context.read<AccountAccessCubit>();
    if (isCreatingAccount) {
      await cubit.signUpWithEmail(
        email: emailController.text,
        password: passwordController.text,
      );
      return;
    }
    await cubit.signInWithEmailPassword(
      email: emailController.text,
      password: passwordController.text,
    );
  }

  Future<void> submitPhone() async {
    final PhoneNumber? parsedPhone = InternationalPhoneNumber.parseMobile(
      value: phoneController.text,
      countryCode: selectedCountryKey,
    );
    if (parsedPhone == null) {
      setState(() {
        phoneError = 'Enter a valid mobile number for this country.';
      });
      return;
    }
    setState(() {
      phoneError = null;
    });
    await context.read<AccountAccessCubit>().requestPhoneOtp(
      phone: parsedPhone.international,
      createUser: isCreatingAccount,
      countryCode: '+$selectedCountryCallingCode',
      countryKey: selectedCountryKey,
    );
  }

  Future<void> requestPasswordRecovery() async {
    if (emailFieldKey.currentState?.validate() != true) return;
    await context.read<AccountAccessCubit>().requestPasswordRecovery(
      email: emailController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool isSupabaseConfigured = context.select<AccountAccessCubit, bool>(
      (AccountAccessCubit cubit) => cubit.configuration.isConfigured,
    );
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: EdgeInsetsDirectional.fromSTEB(22.w, 36.h, 22.w, 32.h),
              children: [
                Container(
                  width: 56.r,
                  height: 56.r,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(18.r),
                  ),
                  child: Icon(
                    Icons.shopping_bag_outlined,
                    color: colors.onPrimaryContainer,
                    size: 28.r,
                  ),
                ),
                SizedBox(height: 22.h),
                Text(
                  'Welcome to Muzboot',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                if (!isSupabaseConfigured) ...[
                  SizedBox(height: 14.h),
                  Container(
                    padding: EdgeInsets.all(14.r),
                    decoration: BoxDecoration(
                      color: colors.errorContainer,
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Text(
                      'This build needs SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY. Pass them with --dart-define before signing in.',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: colors.onErrorContainer),
                    ),
                  ),
                ],
                SizedBox(height: 8.h),
                Text(
                  isCreatingAccount
                      ? 'Create an account to get started.'
                      : 'Sign in to continue to your account.',
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
                SizedBox(height: 22.h),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('Sign in')),
                    ButtonSegment(value: true, label: Text('Create account')),
                  ],
                  selected: {isCreatingAccount},
                  onSelectionChanged: (Set<bool> selection) {
                    setState(() {
                      isCreatingAccount = selection.first;
                    });
                  },
                ),
                SizedBox(height: 12.h),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('Email')),
                    ButtonSegment(value: true, label: Text('Phone')),
                  ],
                  selected: {isPhoneMode},
                  onSelectionChanged: (Set<bool> selection) {
                    setState(() {
                      isPhoneMode = selection.first;
                    });
                  },
                ),
                SizedBox(height: 18.h),
                if (isPhoneMode) ...[
                  Text(
                    isCreatingAccount
                        ? 'Create an account with your phone'
                        : 'Sign in with a one-time code',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  SizedBox(height: 12.h),
                  TextFormField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.telephoneNumber],
                    decoration: InputDecoration(
                      labelText: 'Phone number',
                      hintText: 'Enter your mobile number',
                      errorText: phoneError,
                      prefixIcon: Padding(
                        padding: EdgeInsetsDirectional.only(start: 8.w),
                        child: CustomCountryPickerButton(
                          initialCountryCode: selectedCountryKey,
                          onCountryChanged: (Country country) {
                            setState(() {
                              selectedCountryKey = country.code;
                              selectedCountryCallingCode =
                                  country.phoneCallingCode;
                              phoneError = null;
                            });
                          },
                        ),
                      ),
                      prefixIconConstraints: const BoxConstraints(
                        minWidth: 0,
                        minHeight: 0,
                      ),
                    ),
                    onChanged: (String value) {
                      if (phoneError != null) {
                        setState(() {
                          phoneError = null;
                        });
                      }
                    },
                    onFieldSubmitted: (String value) => submitPhone(),
                  ),
                  SizedBox(height: 12.h),
                  Container(
                    padding: EdgeInsets.all(14.r),
                    decoration: BoxDecoration(
                      color: colors.tertiaryContainer,
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          color: colors.onTertiaryContainer,
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Text(
                            'Keep access to this number. If you lose it and have no recovery method, you may lose this account. A number reassigned by a carrier could receive its verification codes.',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: colors.onTertiaryContainer),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 18.h),
                  BlocSelector<AccountAccessCubit, AccountAccessStates, bool>(
                    selector: (AccountAccessStates state) =>
                        state is AccountAccessWorking ||
                        state is AccountAccessRestoring,
                    builder: (BuildContext context, bool isWorking) {
                      return FilledButton(
                        onPressed: isWorking || !isSupabaseConfigured
                            ? null
                            : submitPhone,
                        child: isWorking
                            ? const CircularProgressIndicator()
                            : const Text('Send verification code'),
                      );
                    },
                  ),
                ] else ...[
                  Form(
                    key: emailFormKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          key: emailFieldKey,
                          controller: emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                          decoration: const InputDecoration(
                            labelText: 'Email address',
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                          validator: (String? value) {
                            final String email = value?.trim() ?? '';
                            if (!EmailValidator.validate(email)) {
                              return 'Enter a valid email address.';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 14.h),
                        TextFormField(
                          controller: passwordController,
                          obscureText: !isPasswordVisible,
                          textInputAction: isCreatingAccount
                              ? TextInputAction.next
                              : TextInputAction.done,
                          autofillHints: isCreatingAccount
                              ? const [AutofillHints.newPassword]
                              : const [AutofillHints.password],
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                            suffixIcon: IconButton(
                              tooltip: isPasswordVisible
                                  ? 'Hide password'
                                  : 'Show password',
                              onPressed: () {
                                setState(() {
                                  isPasswordVisible = !isPasswordVisible;
                                });
                              },
                              icon: Icon(
                                isPasswordVisible
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                              ),
                            ),
                          ),
                          validator: (String? value) {
                            final String password = value ?? '';
                            if (password.isEmpty) return 'Enter your password.';
                            if (isCreatingAccount && password.length < 8) {
                              return 'Use at least 8 characters.';
                            }
                            return null;
                          },
                          onFieldSubmitted: (String value) {
                            if (!isCreatingAccount) submitEmail();
                          },
                        ),
                        if (isCreatingAccount) ...[
                          SizedBox(height: 14.h),
                          TextFormField(
                            controller: confirmPasswordController,
                            obscureText: !isPasswordVisible,
                            textInputAction: TextInputAction.done,
                            decoration: const InputDecoration(
                              labelText: 'Confirm password',
                              prefixIcon: Icon(Icons.lock_reset_outlined),
                            ),
                            validator: (String? value) {
                              if (value != passwordController.text) {
                                return 'Passwords do not match.';
                              }
                              return null;
                            },
                            onFieldSubmitted: (String value) => submitEmail(),
                          ),
                        ],
                        if (!isCreatingAccount) ...[
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: TextButton(
                              onPressed: isSupabaseConfigured
                                  ? requestPasswordRecovery
                                  : null,
                              child: const Text('Forgot password?'),
                            ),
                          ),
                        ],
                        SizedBox(height: 8.h),
                        BlocSelector<
                          AccountAccessCubit,
                          AccountAccessStates,
                          bool
                        >(
                          selector: (AccountAccessStates state) =>
                              state is AccountAccessWorking ||
                              state is AccountAccessRestoring,
                          builder: (BuildContext context, bool isWorking) {
                            return FilledButton(
                              onPressed: isWorking || !isSupabaseConfigured
                                  ? null
                                  : submitEmail,
                              child: isWorking
                                  ? const CircularProgressIndicator()
                                  : Text(
                                      isCreatingAccount
                                          ? 'Create account'
                                          : 'Sign in',
                                    ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
                SizedBox(height: 22.h),
                Row(
                  children: [
                    const Expanded(child: Divider()),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                      child: Text(
                        'or continue with',
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ),
                    const Expanded(child: Divider()),
                  ],
                ),
                SizedBox(height: 16.h),
                BlocSelector<AccountAccessCubit, AccountAccessStates, bool>(
                  selector: (AccountAccessStates state) =>
                      state is AccountAccessWorking ||
                      state is AccountAccessRestoring,
                  builder: (BuildContext context, bool isWorking) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        OutlinedButton.icon(
                          onPressed: isWorking || !isSupabaseConfigured
                              ? null
                              : () => context
                                    .read<AccountAccessCubit>()
                                    .startOAuthSignIn(
                                      provider: OAuthProvider.google,
                                    ),
                          icon: const Icon(
                            Icons.g_mobiledata_rounded,
                            size: 28,
                          ),
                          label: const Text('Continue with Google'),
                        ),
                        SizedBox(height: 10.h),
                        OutlinedButton.icon(
                          onPressed: isWorking || !isSupabaseConfigured
                              ? null
                              : () => context
                                    .read<AccountAccessCubit>()
                                    .startOAuthSignIn(
                                      provider: OAuthProvider.apple,
                                    ),
                          icon: const Icon(Icons.apple_rounded),
                          label: const Text('Continue with Apple'),
                        ),
                      ],
                    );
                  },
                ),
                BlocSelector<AccountAccessCubit, AccountAccessStates, String?>(
                  selector: (AccountAccessStates state) {
                    if (state is AccountAccessFailure) return state.message;
                    if (state is AccountAccessStartupFailure) {
                      return state.message;
                    }
                    return null;
                  },
                  builder: (BuildContext context, String? failureMessage) {
                    if (failureMessage == null) return const SizedBox.shrink();
                    return Padding(
                      padding: EdgeInsets.only(top: 16.h),
                      child: Text(
                        failureMessage,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: colors.error),
                      ),
                    );
                  },
                ),
                BlocSelector<AccountAccessCubit, AccountAccessStates, bool?>(
                  selector: (AccountAccessStates state) =>
                      state is AccountAccessSignedOut
                      ? state.remoteRevocationConfirmed
                      : null,
                  builder:
                      (BuildContext context, bool? remoteRevocationConfirmed) {
                        if (remoteRevocationConfirmed != false) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: EdgeInsets.only(top: 14.h),
                          child: Text(
                            'You are signed out on this device. Remote sign-out could not be confirmed, so the current access token may remain valid until it expires.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        );
                      },
                ),
                BlocSelector<AccountAccessCubit, AccountAccessStates, bool>(
                  selector: (AccountAccessStates state) =>
                      state is AccountAccessOAuthWaiting,
                  builder: (BuildContext context, bool isWaiting) {
                    if (!isWaiting) return const SizedBox.shrink();
                    return Padding(
                      padding: EdgeInsets.only(top: 10.h),
                      child: TextButton(
                        onPressed: context
                            .read<AccountAccessCubit>()
                            .cancelOAuthSignIn,
                        child: const Text('Cancel sign-in'),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
