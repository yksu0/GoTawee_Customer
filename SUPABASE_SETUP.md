# Supabase Authentication Setup

## Overview
This project uses Supabase for authentication with a secure signup flow using PostgreSQL UUIDs and Row Level Security (RLS).

## Database Schema

### Users Table (`public.users`)
```sql
- id: UUID (Primary Key) - Generated with gen_random_uuid()
- auth_id: UUID (Foreign Key to auth.users) - Unique, references Supabase Auth
- email: TEXT (Unique) - User's email address
- first_name: TEXT - User's first name
- last_name: TEXT - User's last name
- phone: TEXT (Nullable) - User's phone number
- avatar_url: TEXT (Nullable) - Profile picture URL
- created_at: TIMESTAMPTZ - Account creation timestamp
- updated_at: TIMESTAMPTZ - Last update timestamp
```

## Security Features

### Row Level Security (RLS)
**Enabled** on the `users` table with the following policies:

1. **Users can view own profile**
   - Users can only SELECT their own profile data
   - Policy: `auth.uid() = auth_id`

2. **Users can update own profile**
   - Users can only UPDATE their own profile data
   - Policy: `auth.uid() = auth_id`

3. **Users can insert own profile**
   - Users can INSERT their profile during signup
   - Policy: `auth.uid() = auth_id`

### Automatic Profile Creation
A database trigger automatically creates a user profile in `public.users` when a new user signs up via Supabase Auth:

```sql
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_new_user();
```

## Authentication Flow

### Signup Process
1. User fills out signup form with:
   - First Name
   - Last Name
   - Email
   - Phone (optional)
   - Password

2. App calls `AuthRepository.signUp()` with user data

3. Supabase Auth creates user in `auth.users` table

4. Database trigger automatically creates profile in `public.users` table

5. User receives email verification (if enabled)

6. User is redirected to home screen

### Login Process
1. User enters email and password

2. App calls `AuthRepository.signIn()`

3. Supabase validates credentials

4. User is authenticated and redirected to home screen

## Code Structure

### Service Layer
- **`lib/services/supabase_service.dart`**
  - Low-level Supabase client wrapper
  - Handles direct Supabase operations
  - Singleton pattern for global access

### Repository Layer
- **`lib/repositories/auth_repository.dart`**
  - High-level authentication operations
  - Abstracts Supabase auth logic from UI
  - Methods: `signUp()`, `signIn()`, `signOut()`, `getUserProfile()`, etc.

### UI Screens
- **`lib/screens/signup_screen.dart`**
  - User registration form
  - Password strength indicator
  - Loading states and error handling
  - Integrated with AuthRepository

- **`lib/screens/login_screen.dart`**
  - User login form
  - Remember me option
  - Loading states and error handling
  - Integrated with AuthRepository

## Environment Variables

Create a `.env` file in the project root:

```env
SUPABASE_URL=https://txwmqwphrhnainfzfoue.supabase.co
SUPABASE_ANON_KEY=your_anon_key_here
```

**Security Note**: 
- Only use the `anon` key in client-side code
- Never use the `service_role` key in Flutter app
- The `.env` file is gitignored for security

## Usage Examples

### Sign Up a New User
```dart
final authRepo = AuthRepository();

try {
  final response = await authRepo.signUp(
    email: 'user@example.com',
    password: 'SecurePass123!',
    firstName: 'John',
    lastName: 'Doe',
    phone: '+1234567890',
  );
  
  if (response.user != null) {
    // User created successfully
    print('User ID: ${response.user!.id}');
  }
} catch (e) {
  print('Signup error: $e');
}
```

### Sign In an Existing User
```dart
final authRepo = AuthRepository();

try {
  final response = await authRepo.signIn(
    email: 'user@example.com',
    password: 'SecurePass123!',
  );
  
  if (response.user != null) {
    // User logged in successfully
    print('Welcome back!');
  }
} catch (e) {
  print('Login error: $e');
}
```

### Get User Profile
```dart
final authRepo = AuthRepository();

try {
  final profile = await authRepo.getUserProfile();
  
  if (profile != null) {
    print('Name: ${profile['first_name']} ${profile['last_name']}');
    print('Email: ${profile['email']}');
  }
} catch (e) {
  print('Error fetching profile: $e');
}
```

### Update User Profile
```dart
final authRepo = AuthRepository();

try {
  await authRepo.updateUserProfile(
    firstName: 'Jane',
    phone: '+9876543210',
  );
  
  print('Profile updated successfully');
} catch (e) {
  print('Update error: $e');
}
```

## Testing the Setup

1. **Run the app**: `flutter run`

2. **Test Signup**:
   - Navigate to signup screen
   - Fill in all required fields
   - Submit the form
   - Check for success message
   - Verify email (if email confirmation is enabled)

3. **Test Login**:
   - Navigate to login screen
   - Enter credentials
   - Submit the form
   - Should redirect to home screen

4. **Verify Database**:
   - Go to Supabase Dashboard > Table Editor
   - Check `public.users` table
   - Verify new user record was created with UUID

## Security Checklist

- Using `anon` key (not `service_role`) in client code
- RLS enabled on `users` table
- Policies restrict access to own data only (`auth.uid()`)
- API keys stored in `.env` file
- `.env` file is gitignored
- UUIDs used for primary keys (not auto-increment)
- Automatic profile creation via database trigger
- Function has immutable search_path for security

## Troubleshooting

### "User already registered" error
- The email is already in use
- User should use login instead or reset password

### "Invalid login credentials" error
- Email or password is incorrect
- Check for typos or use password reset

### "Email not confirmed" error
- User needs to verify email first
- Check spam folder for verification email

### Profile not created after signup
- Check database trigger is active
- Verify trigger function exists
- Check Supabase logs for errors

## Next Steps

Consider implementing:
- [ ] Password reset flow
- [ ] Email verification handling
- [ ] Social authentication (Google, Facebook)
