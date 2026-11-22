# Controller: Firebase setup

## 1. Security rules
Firebase console -> Firestore Database -> Rules tab -> replace everything with
the text of `firestore.rules` -> Publish.

## 2. Create the admin account (once)
1. Authentication -> Users -> Add user
   - Email:    01000000000@controller.app      (the phone + @controller.app)
   - Password: pick one (6+ characters)
   Copy the "User UID" of the new user.
2. Firestore Database -> Start collection -> Collection ID: users
   - Document ID: paste the User UID
   - Fields (all type string):
       name  = Cafe Admin
       phone = 01000000000
       role  = admin
3. In the app log in with phone 01000000000 and that password.

## 3. Then
- Admin: Consoles tab -> Add PlayStation (PS-01 ...), Prices tab -> check prices.
- Customers register in the app (Register tab).
