import pandas as pd
import numpy as np

# Load data
orders = pd.read_csv('orders.csv')
orders['order_date'] = pd.to_datetime(orders['order_date'])

# Calculate RFM metrics
current_date = orders['order_date'].max()

rfm = orders[orders['status'] == 'Delivered'].groupby('customer_id').agg({
    'order_date': lambda x: (current_date - x.max()).days,  # Recency
    'order_id': 'count',                                     # Frequency
    'order_value': 'sum'                                     # Monetary
})

rfm.columns = ['recency', 'frequency', 'monetary']

# Create segments
rfm['segment'] = 'Regular'
rfm.loc[(rfm['frequency'] >= 5) & (rfm['monetary'] >= 10000), 'segment'] = 'VIP'
rfm.loc[(rfm['recency'] > 90) & (rfm['monetary'] >= 5000), 'segment'] = 'At Risk'
rfm.loc[(rfm['frequency'] == 1) & (rfm['recency'] <= 30), 'segment'] = 'New'
rfm.loc[(rfm['recency'] > 180), 'segment'] = 'Lost'

# Analyze segments
segment_analysis = rfm.groupby('segment').agg({
    'recency': 'mean',
    'frequency': 'mean',
    'monetary': ['mean', 'sum', 'count']
}).round(2)

print(segment_analysis)