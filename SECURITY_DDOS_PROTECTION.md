# DDoS Protection & Security Guide

**Database:** Supabase PostgreSQL 17.6.1  
**Project:** Gotawee (txwmqwphrhnainfzfoue)  
**Region:** ap-northeast-2

---

## Built-in Supabase Protections

Your database already has these protections active:

### **Infrastructure Level**
- **Cloudflare CDN** - Absorbs traffic spikes and filters malicious requests
- **Auto-scaling** - Handles legitimate traffic increases
- **Connection pooling (PgBouncer)** - Manages database connections efficiently
- **Geographic distribution** - Multi-region infrastructure

### **Application Level**
- **API rate limiting** - Built into Supabase API
- **Row Level Security (RLS)** - Prevents unauthorized data access
- **JWT authentication** - Validates all authenticated requests
- **HTTPS only** - Encrypted connections

---

## Additional Protections Applied

### **1. Query Timeouts**
**Applied via migration:** `add_query_timeout_and_security_logging`

```sql
-- Prevents long-running queries from consuming resources
ALTER ROLE anon SET statement_timeout = '30s';
ALTER ROLE authenticated SET statement_timeout = '30s';

-- Terminates idle transactions
ALTER ROLE anon SET idle_in_transaction_session_timeout = '5min';
ALTER ROLE authenticated SET idle_in_transaction_session_timeout = '5min';
```

**Protection:** Queries that take longer than 30 seconds are automatically terminated, preventing resource exhaustion.

### **2. Security Logging**
Created `security_logs` table to track suspicious activity:
- Failed login attempts
- Unusual query patterns
- Rate limit violations
- IP addresses of suspicious requests

---

## Vulnerabilities & Mitigations

### **1. Public Endpoint Abuse**

**Vulnerable Endpoints:**
- `GET /rest/v1/restaurants` - Anyone can list restaurants
- `GET /rest/v1/menu_items` - Anyone can list menu items
- `GET /rest/v1/riders` - Anyone can query rider data

**Mitigation Strategies:**

#### **A. Enable Supabase API Rate Limiting**
Go to: **Supabase Dashboard > Settings > API**

Recommended limits:
```
Anonymous requests: 100 requests/minute per IP
Authenticated requests: 500 requests/minute per user
```

#### **B. Implement Client-Side Caching**
```dart
// Cache restaurant data for 5 minutes
final cachedRestaurants = await CacheManager.get('restaurants');
if (cachedRestaurants != null && !isExpired(cachedRestaurants)) {
  return cachedRestaurants;
}
```

#### **C. Use Pagination**
```dart
// Limit results per request
final restaurants = await supabase
  .from('restaurants')
  .select()
  .range(0, 19) // Only 20 items per request
  .limit(20);
```

### **2. Complex Query Attacks**

**Risk:** Expensive JOIN queries can consume database resources

**Example Attack:**
```sql
SELECT * FROM orders o
JOIN order_items oi ON o.id = oi.order_id
JOIN menu_items mi ON oi.item_name = mi.name
JOIN restaurants r ON o.restaurant_id = r.id
JOIN riders rd ON o.rider_id = rd.id
WHERE o.created_at > '2020-01-01'
LIMIT 10000;
```

**Mitigations:**
- **30-second timeout** - Query auto-terminates
- **RLS policies** - Limits data access per user
- **Indexed columns** - Faster query execution

### **3. Connection Exhaustion**

**Risk:** Too many simultaneous connections

**Supabase Limits:**
- Free tier: 60 connections
- Pro tier: 200 connections
- Enterprise: Custom

**Mitigations:**
- **PgBouncer** - Connection pooling (already active)
- **Idle timeout** - Closes inactive connections after 5 minutes
- **Client-side:** Use connection pooling in your apps

---

## Recommended Additional Measures

### **1. Enable Supabase WAF (Web Application Firewall)**
**Location:** Supabase Dashboard > Settings > Security

Features:
- SQL injection protection
- XSS attack prevention
- Bot detection
- Geo-blocking

### **2. Implement Application-Level Rate Limiting**

**In Flutter App:**
```dart
class RateLimiter {
  static final _requests = <String, List<DateTime>>{};
  static const _maxRequests = 10;
  static const _windowSeconds = 60;

  static bool canMakeRequest(String endpoint) {
    final now = DateTime.now();
    final key = endpoint;
    
    _requests[key] ??= [];
    _requests[key]!.removeWhere(
      (time) => now.difference(time).inSeconds > _windowSeconds
    );
    
    if (_requests[key]!.length >= _maxRequests) {
      return false; // Rate limit exceeded
    }
    
    _requests[key]!.add(now);
    return true;
  }
}

// Usage
if (!RateLimiter.canMakeRequest('restaurants')) {
  throw Exception('Too many requests. Please wait.');
}
```

### **3. Monitor Database Performance**

**Supabase Dashboard > Database > Query Performance**

Watch for:
- Slow queries (>1 second)
- High connection count
- Unusual traffic patterns
- Failed authentication attempts

### **4. Set Up Alerts**

**Recommended Alerts:**
- Connection count > 80% of limit
- Query execution time > 10 seconds
- Failed auth attempts > 100/hour
- API error rate > 5%

---

## DDoS Attack Response Plan

### **If Under Attack:**

**1. Immediate Actions (0-5 minutes)**
- Check Supabase Dashboard for traffic spike
- Identify attack source (IP addresses, endpoints)
- Enable stricter rate limits temporarily

**2. Short-term Mitigation (5-30 minutes)**
- Block malicious IP addresses via Cloudflare
- Disable non-critical public endpoints
- Scale up database resources (if on Pro/Enterprise)

**3. Long-term Recovery (30+ minutes)**
- Analyze attack patterns from `security_logs`
- Update RLS policies if needed
- Implement additional WAF rules
- Contact Supabase support for assistance

### **Supabase Support**
- Email: support@supabase.com
- Dashboard: Help > Support
- Discord: https://discord.supabase.com

---

## Security Best Practices

### **DO:**
- Use RLS on all tables
- Validate all user input
- Use prepared statements (Supabase does this automatically)
- Monitor query performance regularly
- Keep API keys in `.env` files
- Use `anon` key only (never `service_role` in client)
- Implement pagination for large datasets
- Cache frequently accessed data

### **DON'T:**
- Expose `service_role` key in client apps
- Allow unlimited query results
- Skip input validation
- Ignore slow query warnings
- Hardcode API keys in source code
- Disable RLS policies
- Allow unauthenticated write operations

---

## Performance Optimization

### **Database Indexes**
All critical columns are indexed:
- `users.auth_id`, `users.email`
- `orders.user_id`, `orders.status`
- `riders.is_online`, `riders.location`
- `menu_items.restaurant_id`, `menu_items.available`

### **Query Optimization Tips**

**Bad:**
```dart
// Fetches ALL orders, then filters in app
final allOrders = await supabase.from('orders').select();
final myOrders = allOrders.where((o) => o.userId == currentUser.id);
```

**Good:**
```dart
// Filters in database (uses RLS + indexes)
final myOrders = await supabase
  .from('orders')
  .select()
  .eq('user_id', currentUser.id)
  .limit(20);
```

---

## Monitoring Checklist

**Daily:**
- [ ] Check error rates in Supabase Dashboard
- [ ] Review slow queries (>1s execution time)
- [ ] Monitor connection count

**Weekly:**
- [ ] Review `security_logs` for suspicious activity
- [ ] Check database size and growth rate
- [ ] Verify all RLS policies are active

**Monthly:**
- [ ] Audit API key usage
- [ ] Review and optimize slow queries
- [ ] Update rate limits based on traffic patterns
- [ ] Test DDoS response procedures

---

## Emergency Contacts

**Supabase Support:**
- Email: support@supabase.com
- Status: https://status.supabase.com
- Discord: https://discord.supabase.com

**Your Team:**
- Database Admin: [Add contact]
- Security Lead: [Add contact]
- DevOps: [Add contact]

---

## Current Protection Status

| Protection | Status | Notes |
|------------|--------|-------|
| RLS Enabled | Active | All tables protected |
| Query Timeouts | Active | 30s limit applied |
| Idle Timeouts | Active | 5min limit applied |
| Security Logging | Active | Table created |
| Connection Pooling | Active | PgBouncer active |
| HTTPS Only | Active | Supabase default |
| Rate Limiting | Needs config | Configure in dashboard |
| WAF | Needs config | Enable in dashboard |
| Monitoring Alerts | Needs config | Set up recommended |

**Legend:**
- Active = Active and configured
- Needs config = Available but needs configuration

---

**Last Updated:** January 11, 2026  
**Next Review:** February 11, 2026
