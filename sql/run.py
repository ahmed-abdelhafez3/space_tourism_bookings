"""Run the six-page Orbit analysis locally. Only aggregate output is printed."""
from pathlib import Path
import argparse
import duckdb
import pandas as pd

HERE = Path(__file__).resolve().parent
FIELDS = """booking_id booking_created_at launch_date booking_status ticket_price_usd
launch_provider launch_site destination seat_class booking_channel loyalty_tier
age previous_spaceflights insurance_purchased training_hours_completed post_flight_rating""".split()

def run(path):
    data = pd.read_excel(path, usecols=FIELDS, engine="openpyxl")
    with duckdb.connect() as db:
        db.register("workbook", data)
        for script in sorted(HERE.glob("[0-9]*.sql")):
            print("\n", script.name)
            for statement in db.extract_statements(script.read_text(encoding="utf-8")):
                db.execute(statement)
                if statement.type.name == "SELECT":
                    print(db.fetchdf().to_string(index=False, float_format="{:,.2f}".format))

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("workbook", type=Path, nargs="?",
                        default=HERE.parent / "space_tourism_bookings_cleaned.xlsx")
    run(parser.parse_args().workbook)
