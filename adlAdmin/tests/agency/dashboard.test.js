// Mock the database before importing the controller
jest.mock('../../src/config/db.js', () => ({
  default: {
    query: jest.fn()
  }
}));

const db = require('../../src/config/db.js').default;
const { dashboard } = require('../../src/controllers/agency/dashboard.controller.js');

describe('Agency Dashboard Controller', () => {
  let req, res;

  beforeEach(() => {
    req = {
      session: {
        user: {
          id: 1,
          role: 'AGENCY'
        }
      }
    };

    res = {
      render: jest.fn(),
      status: jest.fn().mockReturnThis()
    };

    jest.clearAllMocks();
  });

  describe('dashboard', () => {
    it('should render dashboard for agency user with seller data', async () => {
      // Mock seller data
      const mockSeller = { id: 1, name: 'Test Seller', user_id: 1 };
      const mockPurchaseHistory = [
        { id: 1, gold_amount: 100, user_name: 'User1', created_at: '2023-01-01' }
      ];
      const mockSellHistory = [
        { id: 2, gold_amount: 50, user_name: 'User2', status: 'success', created_at: '2023-01-02' }
      ];
      const mockStats = { total_gold_purchased: 100, total_gold_sold: 50 };

      db.query.mockImplementation((query, params) => {
        if (query.includes('sellers')) {
          return Promise.resolve([[mockSeller]]);
        } else if (query.includes('admin_credit')) {
          return Promise.resolve([mockPurchaseHistory]);
        } else if (query.includes('user_transfer') && query.includes('ORDER BY')) {
          return Promise.resolve([mockSellHistory]);
        } else if (query.includes('SUM')) {
          return Promise.resolve([mockStats]);
        }
        return Promise.resolve([[]]);
      });

      await dashboard(req, res);

      expect(db.query).toHaveBeenCalledTimes(4);
      expect(res.render).toHaveBeenCalledWith('agency/dashboard', {
        pageTitle: 'Dashboard',
        activePage: 'dashboard',
        isAgencyUser: true,
        agency: mockSeller,
        stats: { ...mockStats, remaining_balance: 50 },
        purchaseHistory: mockPurchaseHistory,
        sellHistory: mockSellHistory
      });
    });

    it('should render dashboard for admin user', async () => {
      req.session.user.role = 'ADMIN';

      const mockRows = [{ total_sellers: 5 }];

      db.query.mockResolvedValue([mockRows]);

      await dashboard(req, res);

      expect(res.render).toHaveBeenCalledWith('agency/dashboard', {
        pageTitle: 'Dashboard',
        activePage: 'dashboard',
        isAgencyUser: false,
        totalAgencies: 5,
        totalAgents: 0,
        totalEarnings: 0
      });
    });

    it('should handle seller not found', async () => {
      db.query.mockResolvedValue([[]]);

      await dashboard(req, res);

      expect(res.render).toHaveBeenCalledWith('agency/dashboard', {
        pageTitle: 'Dashboard',
        activePage: 'dashboard',
        isAgencyUser: false,
        error: 'Seller not found',
        stats: {},
        purchaseHistory: [],
        sellHistory: []
      });
    });

    it('should handle errors', async () => {
      db.query.mockRejectedValue(new Error('DB Error'));

      await dashboard(req, res);

      expect(res.render).toHaveBeenCalledWith('agency/dashboard', {
        pageTitle: 'Dashboard',
        activePage: 'dashboard',
        isAgencyUser: false,
        error: 'Something went wrong',
        totalAgencies: 0,
        totalAgents: 0,
        totalEarnings: 0
      });
    });
  });
});