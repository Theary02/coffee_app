
Make sure the following are installed:

Flutter SDK
Install Flutter

PostgreSQL
Install PostgreSQL

Optional: VS Code or Android Studio for development

Setup Instructions

1. Extract the Project

Unzip the project folder to your local machine.

2. Create the Database

Open a terminal and create a PostgreSQL database:

   createdb -U postgres coffeeApp

Replace coffeeApp with another name if you want, but update the Flutter app’s database connection accordingly.

3. Restore the Database

Run the following command to import the database schema and data:

    psql -U postgres -d coffeeApp -f coffeeApp.sql


4. Update Flutter Database Configuration

Check the database connection in your Flutter app (e.g., lib/config.dart or wherever your DB connection is set):

   const String dbHost = 'localhost';
   const int dbPort = 5432;
   const String dbUser = 'postgres';
   const String dbPassword = 'your_password';
   const String dbName = 'coffeeApp';

Make sure these match your local PostgreSQL setup.

5. Install Flutter Dependencies

In the project root, run:

    flutter pub get 


6. Run the App

Launch the app on your emulator or device:

    flutter run
Tips

Always make a backup of the database before restoring.

If you make changes to the database, you can update coffee_db.sql with:

pg_dump -U postgres -d coffeeApp -f coffee_db.sql

For deployment, consider using environment variables for database credentials.
