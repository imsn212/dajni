---
name: forms
description: >
  Implement robust forms in Flutter using Form, TextFormField, and FormState. Covers
  validation, focus management, keyboard types, and error handling. Use when building
  login, registration, or data entry screens.
---

# Forms & Validation

## Purpose

Forms are the primary way users input data. A poorly implemented form is frustrating to use.
This skill covers how to use Flutter's `Form` widget correctly to manage validation, focus nodes,
keyboard types, and error states without writing spaghetti code.

## When to Activate

- Building Login or Registration screens
- Building Settings or Profile editing screens
- Creating data entry flows (e.g., adding a new product, creating a post)
- When users complain about the keyboard blocking inputs

## When NOT to Activate

- A single, isolated search bar (just use a `TextField` with `onChanged` or `onSubmitted`)

---

## 1. The Form Widget & GlobalKey

Always wrap multiple related inputs in a `Form` widget. It allows you to validate and save all fields at once.

```dart
// 1. Create a GlobalKey for the form
final _formKey = GlobalKey<FormState>();

// 2. Wrap inputs in a Form
Form(
  key: _formKey,
  child: Column(
    children: [
      TextFormField(...),
      TextFormField(...),
      ElevatedButton(
        onPressed: () {
          // 3. Trigger validation
          if (_formKey.currentState!.validate()) {
            _formKey.currentState!.save();
            _submitData();
          }
        },
        child: Text('Submit'),
      ),
    ],
  ),
)
```

---

## 2. Validation Logic

Keep validation logic clean. For complex apps, extract validators into a separate utility class so they can be unit-tested.

```dart
// core/utils/validators.dart
class Validators {
  static String? required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    return null;
  }

  static String? email(String? value) {
    final req = required(value);
    if (req != null) return req;
    
    final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!regex.hasMatch(value!)) {
      return 'Please enter a valid email address';
    }
    return null;
  }
}

// In your UI:
TextFormField(
  validator: Validators.email,
  onSaved: (val) => _email = val,
)
```

---

## 3. Keyboard Types & Input Actions

Help the user by showing the correct keyboard layout.

```dart
// ✅ Correct keyboard settings for an email field
TextFormField(
  keyboardType: TextInputType.emailAddress, // Shows @ on keyboard
  textInputAction: TextInputAction.next,    // Shows "Next" instead of "Return"
  autofillHints: const [AutofillHints.email], // Allows OS to suggest saved emails
  autocorrect: false,                       // Don't autocorrect emails!
)

// ✅ Correct keyboard settings for a password field
TextFormField(
  obscureText: true,                        // Hides characters
  keyboardType: TextInputType.visiblePassword,
  textInputAction: TextInputAction.done,    // Shows "Done" or checkmark
  autofillHints: const [AutofillHints.password],
)
```

---

## 4. Focus Management

When the user taps "Next" on the keyboard, focus should automatically jump to the next field.

```dart
// Define focus nodes
final _emailFocus = FocusNode();
final _passwordFocus = FocusNode();

@override
void dispose() {
  _emailFocus.dispose();
  _passwordFocus.dispose();
  super.dispose();
}

// In the Form:
TextFormField(
  focusNode: _emailFocus,
  textInputAction: TextInputAction.next,
  onEditingComplete: () => _passwordFocus.requestFocus(), // Jump to password
)

TextFormField(
  focusNode: _passwordFocus,
  textInputAction: TextInputAction.done,
  onEditingComplete: () => _submit(), // Trigger submission
)
```

---

## 5. Handling the Keyboard Overlap

When the keyboard appears, it can cover inputs.

**Flutter Strategy:**
1. Ensure the `Scaffold` has `resizeToAvoidBottomInset: true` (this is the default).
2. Wrap your `Form` inside a `SingleChildScrollView`.
3. Give the scroll view enough padding at the bottom so the last field can scroll up.

```dart
Scaffold(
  body: SingleChildScrollView(
    padding: const EdgeInsets.all(16).copyWith(
      // Add extra padding at bottom just in case
      bottom: MediaQuery.viewInsetsOf(context).bottom + 16,
    ),
    child: Form(...),
  ),
)
```

---

## 6. Autovalidation Mode

Control *when* errors appear.

- `AutovalidateMode.disabled`: Only shows errors after the user presses Submit. (Best UX for initial entry).
- `AutovalidateMode.onUserInteraction`: Shows errors as soon as the user interacts with the field.
- `AutovalidateMode.always`: Shows errors immediately on screen load. (Usually terrible UX).

```dart
// ✅ Recommended approach
Form(
  // Default is disabled. If you want real-time feedback after the first failure,
  // toggle a boolean in state when the user hits submit.
  autovalidateMode: _hasSubmitted ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
  child: ...,
)
```

---

## Anti-Patterns

❌ **Manually checking `controller.text.isEmpty` on a submit button** — Use `FormState.validate()`.
❌ **Forgetting `dispose()` on `TextEditingController` and `FocusNode`** — Causes massive memory leaks.
❌ **`TextField` instead of `TextFormField` inside a `Form`** — `TextField` doesn't hook into the `Form` widget's validation engine.
❌ **Leaving out `TextInputType`** — Forcing a user to switch to the number keyboard manually to enter a phone number is bad UX.

---

## Implementation Checklist

- [ ] All forms use the `Form` widget with a `GlobalKey<FormState>`.
- [ ] `TextFormField` is used instead of `TextField` for inputs requiring validation.
- [ ] All inputs have the correct `TextInputType` and `TextInputAction`.
- [ ] Inputs support password managers via `autofillHints`.
- [ ] `FocusNode` is used to jump between fields when pressing "Next".
- [ ] All controllers and focus nodes are properly disposed.
- [ ] Validators are extracted into testable functions in `utils/`.

---

## References

- [Flutter Forms Guide](https://docs.flutter.dev/cookbook/forms)
- [Validation in Flutter](https://docs.flutter.dev/cookbook/forms/validation)
