document.addEventListener('DOMContentLoaded', () => {
  
  // Navigation
  const navBtns = document.querySelectorAll('.nav-btn');
  const views = document.querySelectorAll('.view');
  const pageTitle = document.getElementById('page-title');

  navBtns.forEach(btn => {
    btn.addEventListener('click', () => {
      // Update Active Navigation
      navBtns.forEach(b => b.classList.remove('active'));
      btn.classList.add('active');

      // Update View
      const targetView = btn.getAttribute('data-view');
      views.forEach(v => {
        v.classList.remove('active');
        if (v.id === `view-${targetView}`) {
          v.classList.add('active');
        }
      });

      // Update Header Title
      pageTitle.innerText = btn.innerText;

      // Conditional Logic depending on view
      if (targetView === 'dashboard') {
        loadDashboardData();
      }
    });
  });

  // Load Initial Data
  loadDashboardData();

  // API Calls & Handlers
  async function loadDashboardData() {
    try {
      const resp = await fetch('/bridges');
      const data = await resp.json();

      const tbody = document.getElementById('bridges-tbody');
      tbody.innerHTML = '';

      let totalBudget = 0;

      data.forEach(bridge => {
        const tr = document.createElement('tr');
        
        const budget = Number(bridge.revised_budget) > 0 ? Number(bridge.revised_budget) : Number(bridge.initial_budget);
        totalBudget += budget;

        tr.innerHTML = `
          <td><strong>${bridge.code}</strong></td>
          <td>${bridge.district}</td>
          <td>${bridge.janpad}</td>
          <td><span style="color:var(--accent-color)">${bridge.scheme}</span></td>
          <td>₹${budget.toLocaleString('en-IN')}</td>
          <td><button class="btn-small" onclick="deleteBridge('${bridge.code}')">Delete</button></td>
        `;
        tbody.appendChild(tr);
      });

      // Update Stats
      document.getElementById('stat-total').innerText = data.length || 0;
      document.getElementById('stat-budget').innerText = `₹${totalBudget.toLocaleString('en-IN')}`;

      // Fetch Delayed
      fetchDelayedStats();
    } catch (e) {
      console.error("Error loading dashboard", e);
    }
  }

  async function fetchDelayedStats() {
    try {
      const resp = await fetch('/delayed');
      const data = await resp.json();
      document.getElementById('stat-delayed').innerText = data.length || 0;
    } catch(e) {
      console.error(e);
    }
  }

  // Delete Bridge
  window.deleteBridge = async (code) => {
    if(!confirm(`Are you sure you want to delete bridge ${code}?`)) return;
    try {
      const resp = await fetch(`/deleteBridge/${code}`, { method: 'DELETE' });
      if(resp.ok) {
        alert("Deleted successfully");
        loadDashboardData(); // refresh
      }
    } catch(e) {
      console.error(e);
    }
  };

  // Add Bridge Form
  document.getElementById('form-add-bridge').addEventListener('submit', async (e) => {
    e.preventDefault();
    const formData = new FormData(e.target);
    const body = Object.fromEntries(formData.entries());

    try {
      const resp = await fetch('/addBridge', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(body)
      });
      if(resp.ok) {
        alert("Bridge added successfully");
        e.target.reset();
        document.querySelector('[data-view="dashboard"]').click();
      } else {
        alert("Failed to add bridge");
      }
    } catch(err) {
      console.error(err);
    }
  });

  // Add Expense Form
  document.getElementById('form-add-expense').addEventListener('submit', async (e) => {
    e.preventDefault();
    const formData = new FormData(e.target);
    const body = Object.fromEntries(formData.entries());
    
    // Default empty to 0
    body.april = body.april || 0;
    body.may = body.may || 0;
    body.june = body.june || 0;

    try {
      const resp = await fetch('/addExpense', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(body)
      });
      if(resp.ok) {
        alert("Expense recorded successfully");
        e.target.reset();
      } else {
        alert("Failed to add expense");
      }
    } catch(err) {
      console.error(err);
    }
  });

  // District Search
  document.getElementById('btn-district-search').addEventListener('click', async () => {
    const query = document.getElementById('input-district-search').value;
    if(!query) return;

    try {
      const resp = await fetch(`/district/${query}`);
      const data = await resp.json();
      
      const container = document.getElementById('district-dashboard-results');
      
      if(data.message) {
        container.innerHTML = `<p style="color:var(--text-secondary)">No records found for ${query}.</p>`;
        return;
      }

      container.innerHTML = `
        <div class="glass" style="margin-top: 1rem;">
          <h3 style="margin-bottom: 1rem; color: var(--accent-color);">District: ${data.district}</h3>
          <div class="stats-grid" style="margin-bottom:0;">
            <div class="stat-card" style="background: rgba(255,255,255,0.02); border-color: rgba(255,255,255,0.05)">
              <h3>Total Bridges</h3>
              <p>${data.total_bridges}</p>
            </div>
            <div class="stat-card" style="background: rgba(255,255,255,0.02); border-color: rgba(255,255,255,0.05)">
              <h3>Budget Utilization</h3>
              <p>${data.percent}%</p>
            </div>
            <div class="stat-card" style="background: rgba(255,255,255,0.02); border-color: rgba(255,255,255,0.05)">
              <h3>Remaining Budget</h3>
              <p>₹${data.remaining.toLocaleString('en-IN')}</p>
            </div>
          </div>
        </div>
      `;
    } catch(err) {
      console.error(err);
    }
  });

  // Export
  document.getElementById('btn-export').addEventListener('click', () => {
    window.location.href = '/export';
  });

});
