# Measure catalog

## Reservations

Volume · #,0

```dax
COUNTROWS('Bookings')
```

## Confirmed

Volume · #,0

```dax
CALCULATE([Reservations], KEEPFILTERS('Status'[Status] = "Confirmed")) + 0
```

## Cancelled

Volume · #,0

```dax
CALCULATE([Reservations], KEEPFILTERS('Status'[Status] = "Cancelled")) + 0
```

## Waitlisted

Volume · #,0

```dax
CALCULATE([Reservations], KEEPFILTERS('Status'[Status] = "Waitlisted")) + 0
```

## Pending

Volume · #,0

```dax
CALCULATE([Reservations], KEEPFILTERS('Status'[Status] = "Pending Payment")) + 0
```

## Confirmation rate

Volume · 0.00%

```dax
DIVIDE([Confirmed],[Reservations])
```

## Cancellation rate

Volume · 0.00%

```dax
DIVIDE([Cancelled],[Reservations])
```

## Open cases

Volume · #,0

```dax
[Pending] + [Waitlisted]
```

## Ticket value

Pricing · "$"#,0

```dax
SUM('Bookings'[USD])
```

## Confirmed USD

Pricing · "$"#,0

```dax
CALCULATE([Ticket value],KEEPFILTERS('Status'[Status]="Confirmed"))
```

## Mean ticket

Pricing · "$"#,0

```dax
AVERAGE('Bookings'[USD])
```

## Median ticket

Pricing · "$"#,0

```dax
MEDIAN('Bookings'[USD])
```

## Value share

Pricing · 0.00%

```dax
DIVIDE([Confirmed USD],CALCULATE([Confirmed USD],ALLSELECTED('Destination'[Destination])))
```

## Value rank

Pricing · #,0

```dax
IF(ISINSCOPE('Destination'[Destination]),RANKX(ALLSELECTED('Destination'[Destination]),[Confirmed USD],,DESC,Dense))
```

## Insured share

Profile · 0.00%

```dax
AVERAGE('Bookings'[Insured])
```

## Training hours

Profile · 0.0

```dax
AVERAGE('Bookings'[Training])
```

## Advance days

Profile · 0.0

```dax
AVERAGE('Bookings'[Lead days])
```

## Rated

Profile · #,0

```dax
COUNT('Bookings'[Rating])
```

## Avg rating

Profile · 0.00

```dax
AVERAGE('Bookings'[Rating])
```

## Date exceptions

Profile · #,0

```dax
[Reservations]-COUNT('Bookings'[Lead days])
```

## First timers

Profile · #,0

```dax
CALCULATE([Reservations],'Bookings'[Previous]=0)
```

## Bookings MTD

Time · #,0

```dax
TOTALMTD([Reservations],'Calendar'[Date])
```

## Bookings QTD

Time · #,0

```dax
TOTALQTD([Reservations],'Calendar'[Date])
```

## Bookings YTD

Time · #,0

```dax
TOTALYTD([Reservations],'Calendar'[Date])
```

## YoY change

Time · +0.0%;-0.0%;0.0%

```dax
VAR StartDay = MIN('Calendar'[Date])
VAR EndDay = MAX('Calendar'[Date])
VAR Prior = CALCULATE([Reservations], DATEADD('Calendar'[Date],-1,YEAR))
VAR FirstDay = CALCULATE(MIN('Bookings'[Booked]),REMOVEFILTERS())
VAR LastDay = CALCULATE(MAX('Bookings'[Booked]),REMOVEFILTERS())
RETURN IF(EDATE(StartDay,-12)>=FirstDay && EndDay<=LastDay && DATEDIFF(StartDay,EndDay,YEAR)=0 && DAY(StartDay)=1 && EOMONTH(EndDay,0)=EndDay && MONTH(StartDay)=1 && MONTH(EndDay)=12,DIVIDE([Reservations]-Prior,Prior))
```

## MoM change

Time · +0.0%;-0.0%;0.0%

```dax
VAR StartDay = MIN('Calendar'[Date])
VAR EndDay = MAX('Calendar'[Date])
VAR Prior = CALCULATE([Reservations], DATEADD('Calendar'[Date],-1,MONTH))
VAR FirstDay = CALCULATE(MIN('Bookings'[Booked]),REMOVEFILTERS())
VAR LastDay = CALCULATE(MAX('Bookings'[Booked]),REMOVEFILTERS())
RETURN IF(EDATE(StartDay,-1)>=FirstDay && EndDay<=LastDay && DATEDIFF(StartDay,EndDay,MONTH)=0 && DAY(StartDay)=1 && EOMONTH(EndDay,0)=EndDay ,DIVIDE([Reservations]-Prior,Prior))
```

## Selection title

Context · Text

```dax
SELECTEDVALUE('Destination'[Destination],"Mission portfolio") & "    /    " & FORMAT([Reservations],"#,0") & " bookings" 
```

