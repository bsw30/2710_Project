# Running the Tiny Time project on a Mac

You'll need [Homebrew](https://brew.sh/) and Python 3.

## 1. Get the latest code

If you don't have the project folder yet:

```bash
git clone https://github.com/bsw30/2710_Project.git
cd 2710_Project
```

If you already have the folder, go into it and run `git pull`. Then run `ls` and check that you see `app.py` and the `.sql` files. If they're missing, your copy is out of date.

If you already have a folder called `2710_project` that isn't a git copy, clone into a new name instead (for example `git clone https://github.com/bsw30/2710_Project.git 2710_Project_fresh`). Mac folder names ignore capitalization, so a second folder with the same name would collide with the first.

## 2. Install and start MySQL

```bash
brew install mysql
brew services start mysql
```

## 3. Make `mysql` use the Homebrew version

```bash
export PATH="$(brew --prefix mysql)/bin:$PATH"
```

## 4. Load the database, in this order

```bash
mysql -u root < Main_Schema.sql
mysql -u root < Data_History.sql
mysql -u root < Procedures_Views.sql
```

Order Matters.

**If you get `Access denied for user 'root'@'localhost'`:** you probably have an older MySQL

1. Restart the Homebrew server and check it:

   ```bash
   brew services restart mysql
   brew services list
   ```

   The `mysql` line should say `started`.

2. Run the three commands in step 4 again.

## 5. Set up Python

```bash
python3 -m venv venv
source venv/bin/activate
pip install flask mysql-connector-python
```

## 6. Run the app

```bash
python3 app.py
```

Then open http://127.0.0.1:5000 in your browser. 

**If Flask says port 5000 is in use, or you see a blank 403 page:** macOS uses port 5000 for AirPlay. Run the app in port 5001:

```bash
flask --app app run --port 5001 --debug
```

and go to http://127.0.0.1:5001 instead. 
