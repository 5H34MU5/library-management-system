const gemini = require('../../src/config/gemini');
const aiRepository = require('../../src/repositories/ai.repository');
const aiService = require('../../src/services/ai.service');
const ApiError = require('../../src/utils/ApiError');

jest.mock('../../src/config/gemini', () => ({
  models: {
    generateContent: jest.fn(),
  },
}));

jest.mock('../../src/repositories/ai.repository', () => ({
  getMemberById: jest.fn(),
  getMemberBorrowingHistory: jest.fn(),
  getBooks: jest.fn(),
  getBookCount: jest.fn(),
  getCategories: jest.fn(),
  getCategoryById: jest.fn(),
  getBorrowingStatistics: jest.fn(),
}));

jest.mock('../../src/config/environment', () => ({
  gemini: {
    model: 'test-model',
    timeoutMs: 1234,
  },
}));

jest.mock('../../src/config/logger', () => ({
  warn: jest.fn(),
}));

const categories = [
  { id: 1, name: 'Computer Science', description: 'Computing' },
  { id: 2, name: 'Information Technology', description: 'Technology' },
  { id: 3, name: 'Literature', description: 'Literary works' },
];

const book = {
  book_id: 10,
  title: 'Artificial Intelligence: A Modern Approach',
  description: 'A guide to artificial intelligence.',
  authors: 'Stuart Russell, Peter Norvig',
  category: 'Computer Science',
  available_copies: 2,
};

function makeHistory(daysAgo) {
  const date = new Date();
  date.setUTCHours(0, 0, 0, 0);
  date.setUTCDate(date.getUTCDate() - daysAgo);

  return {
    borrowing_date: date.toISOString().slice(0, 10),
    total_borrowings: 1,
  };
}

describe('AI service', () => {
  beforeEach(() => {
    jest.clearAllMocks();
    aiRepository.getCategories.mockResolvedValue(categories);
  });

  describe('recommendations', () => {
    it('returns personalised recommendations for an existing member', async () => {
      aiRepository.getMemberById.mockResolvedValue({ id: 1 });
      aiRepository.getMemberBorrowingHistory.mockResolvedValue([
        {
          book_id: 1,
          category: 'Computer Science',
          authors: 'Stuart Russell',
        },
      ]);
      aiRepository.getBooks.mockResolvedValue([
        { ...book, book_id: 1 },
        book,
      ]);

      const result = await aiService.getRecommendations(1, 2);

      expect(result.member_id).toBe(1);
      expect(result.recommendations).toHaveLength(1);
      expect(result.recommendations[0]).toMatchObject({
        book_id: 10,
        recommendation_score: 5,
        reason: expect.stringContaining('Computer Science'),
      });
      expect(aiRepository.getBooks).toHaveBeenCalledWith({
        limit: 500,
        offset: 0,
        availableOnly: true,
      });
    });

    it('returns general recommendations for a member without history', async () => {
      aiRepository.getMemberById.mockResolvedValue({ id: 2 });
      aiRepository.getMemberBorrowingHistory.mockResolvedValue([]);
      aiRepository.getBooks.mockResolvedValue([book]);

      const result = await aiService.getRecommendations(2, 10);

      expect(result.recommendations[0].reason).toBe(
        'Explore something new from the library catalogue'
      );
    });

    it('rejects a nonexistent member before fetching recommendations', async () => {
      aiRepository.getMemberById.mockResolvedValue(null);

      await expect(aiService.getRecommendations(999, 10)).rejects.toEqual(
        new ApiError(404, 'Member not found')
      );
      expect(aiRepository.getMemberBorrowingHistory).not.toHaveBeenCalled();
      expect(aiRepository.getBooks).not.toHaveBeenCalled();
    });

    it('returns an empty result when no books are available', async () => {
      aiRepository.getMemberById.mockResolvedValue({ id: 1 });
      aiRepository.getMemberBorrowingHistory.mockResolvedValue([]);
      aiRepository.getBooks.mockResolvedValue([]);

      await expect(aiService.getRecommendations(1, 10)).resolves.toEqual({
        member_id: 1,
        recommendations: [],
      });
    });
  });

  describe('intelligent search', () => {
    beforeEach(() => {
      aiRepository.getBookCount.mockResolvedValue(1);
      aiRepository.getBooks.mockResolvedValue([book]);
    });

    it('uses interpreted natural-language keywords', async () => {
      gemini.models.generateContent.mockResolvedValue({
        text: JSON.stringify({
          search_keywords: ['programming'],
          possible_book_titles: [],
          author_names: [],
          category_id: null,
        }),
      });

      const result = await aiService.searchBooks({
        query: 'books about programming',
        page: 1,
        limit: 10,
      });

      expect(result.books).toEqual([book]);
      expect(aiRepository.getBooks).toHaveBeenCalledWith(
        expect.objectContaining({
          searchTerms: expect.arrayContaining(['programming']),
        })
      );
    });

    it('supports exact titles and authors', async () => {
      gemini.models.generateContent.mockResolvedValue({
        text: JSON.stringify({
          search_keywords: [],
          possible_book_titles: ['Things Fall Apart'],
          author_names: ['Ngugi wa Thiong\'o'],
          category_id: null,
        }),
      });

      const result = await aiService.searchBooks({
        query: 'Things Fall Apart',
        page: 1,
        limit: 10,
      });

      expect(result.books).toEqual([book]);
      expect(aiRepository.getBooks).toHaveBeenCalledWith(
        expect.objectContaining({
          searchTerms: expect.arrayContaining([
            'Things Fall Apart',
            'Ngugi wa Thiong\'o',
          ]),
        })
      );
    });

    it('uses a category-only search for category queries', async () => {
      gemini.models.generateContent.mockResolvedValue({
        text: JSON.stringify({
          search_keywords: [],
          possible_book_titles: [],
          author_names: [],
          category_id: 3,
        }),
      });
      aiRepository.getBookCount.mockResolvedValue(6);
      aiRepository.getBooks.mockResolvedValue([
        { ...book, book_id: 1, category: 'Literature' },
      ]);

      const result = await aiService.searchBooks({
        query: 'Literature',
        page: 1,
        limit: 10,
      });

      expect(result.meta.total).toBe(6);
      expect(aiRepository.getBooks).toHaveBeenCalledWith(
        expect.objectContaining({
          categoryId: 3,
          searchTerms: [],
        })
      );
    });

    it('returns an empty result for unmatched queries', async () => {
      gemini.models.generateContent.mockResolvedValue({
        text: JSON.stringify({
          search_keywords: ['not-in-catalogue'],
          possible_book_titles: [],
          author_names: [],
          category_id: null,
        }),
      });
      aiRepository.getBooks.mockResolvedValue([]);
      aiRepository.getBookCount.mockResolvedValue(0);

      const result = await aiService.searchBooks({
        query: 'not-in-catalogue',
        page: 1,
        limit: 10,
      });

      expect(result).toEqual({
        books: [],
        meta: { page: 1, limit: 10, total: 0, total_pages: 0 },
      });
    });

    it('keeps an explicit category filter authoritative', async () => {
      gemini.models.generateContent.mockResolvedValue({
        text: JSON.stringify({
          search_keywords: ['networking'],
          possible_book_titles: [],
          author_names: [],
          category_id: 1,
        }),
      });

      await aiService.searchBooks({
        query: 'networking',
        categoryId: 2,
        page: 1,
        limit: 10,
      });

      expect(aiRepository.getBooks).toHaveBeenCalledWith(
        expect.objectContaining({ categoryId: 2 })
      );
    });

    it('rejects an invalid explicit category', async () => {
      await expect(
        aiService.searchBooks({
          query: 'books',
          categoryId: 999,
          page: 1,
          limit: 10,
        })
      ).rejects.toEqual(new ApiError(404, 'Category not found'));
      expect(gemini.models.generateContent).not.toHaveBeenCalled();
    });

    it('calculates pagination from the database total', async () => {
      gemini.models.generateContent.mockResolvedValue({
        text: JSON.stringify({
          search_keywords: ['computer'],
          possible_book_titles: [],
          author_names: [],
          category_id: null,
        }),
      });
      aiRepository.getBookCount.mockResolvedValue(55);
      aiRepository.getBooks.mockResolvedValue(
        Array.from({ length: 10 }, (_, index) => ({
          ...book,
          book_id: index + 1,
        }))
      );

      const result = await aiService.searchBooks({
        query: 'computer',
        page: 3,
        limit: 10,
      });

      expect(result.meta).toEqual({
        page: 3,
        limit: 10,
        total: 55,
        total_pages: 6,
      });
      expect(result.books).toHaveLength(10);
    });

    it('prevents duplicate records in combined searches', async () => {
      gemini.models.generateContent.mockResolvedValue({
        text: JSON.stringify({
          search_keywords: ['computer', 'network'],
          possible_book_titles: [],
          author_names: [],
          category_id: null,
        }),
      });
      aiRepository.getBooks.mockResolvedValue([book, { ...book }]);
      aiRepository.getBookCount.mockResolvedValue(1);

      const result = await aiService.searchBooks({
        query: 'computer network',
        page: 1,
        limit: 10,
      });

      expect(result.books).toHaveLength(1);
      expect(result.meta.total).toBe(1);
    });

    it('falls back to database search when Gemini fails', async () => {
      gemini.models.generateContent.mockRejectedValue(
        new Error('Gemini unavailable')
      );

      const result = await aiService.searchBooks({
        query: 'Ngugi',
        page: 1,
        limit: 10,
      });

      expect(result.books).toEqual([book]);
      expect(aiRepository.getBooks).toHaveBeenCalled();
    });

    it('falls back to database search when Gemini returns invalid JSON', async () => {
      gemini.models.generateContent.mockResolvedValue({
        text: 'not valid json',
      });

      const result = await aiService.searchBooks({
        query: 'Ngugi',
        page: 1,
        limit: 10,
      });

      expect(result.books).toEqual([book]);
    });

    it('uses a bounded timeout and disables retries', async () => {
      gemini.models.generateContent.mockResolvedValue({
        text: JSON.stringify({
          search_keywords: ['Ngugi'],
          possible_book_titles: [],
          author_names: [],
          category_id: null,
        }),
      });

      await aiService.searchBooks({
        query: 'Ngugi',
        page: 1,
        limit: 10,
      });

      expect(gemini.models.generateContent).toHaveBeenCalledWith(
        expect.objectContaining({
          config: expect.objectContaining({
            httpOptions: expect.objectContaining({
              timeout: 1234,
              retryOptions: { attempts: 1 },
            }),
          }),
        })
      );
    });
  });

  describe('demand forecasting', () => {
    it('returns a forecast without a category', async () => {
      aiRepository.getBorrowingStatistics.mockResolvedValue({
        history: Array.from({ length: 60 }, (_, index) =>
          makeHistory(index)
        ),
      });

      const result = await aiService.forecastDemand(undefined, 30);

      expect(result.category_id).toBeNull();
      expect(result.forecasted_borrowings).toBe(30);
      expect(result.trend).toBe('stable');
    });

    it('returns a category forecast', async () => {
      aiRepository.getCategoryById.mockResolvedValue(categories[0]);
      aiRepository.getBorrowingStatistics.mockResolvedValue({
        history: Array.from({ length: 30 }, (_, index) =>
          makeHistory(index)
        ),
      });

      const result = await aiService.forecastDemand(1, 14);

      expect(result.category_id).toBe(1);
      expect(result.forecast_days).toBe(14);
    });

    it('handles empty history', async () => {
      aiRepository.getBorrowingStatistics.mockResolvedValue({ history: [] });

      await expect(aiService.forecastDemand(undefined, 30)).resolves.toEqual({
        category_id: null,
        forecast_days: 30,
        forecasted_borrowings: 0,
        average_daily_borrowings: 0,
        trend: 'insufficient_data',
        historical_data: [],
      });
    });

    it('marks sparse history as insufficient for a trend', async () => {
      aiRepository.getBorrowingStatistics.mockResolvedValue({
        history: Array.from({ length: 10 }, (_, index) =>
          makeHistory(index)
        ),
      });

      const result = await aiService.forecastDemand(undefined, 30);

      expect(result.trend).toBe('insufficient_data');
    });

    it('rejects an invalid category', async () => {
      aiRepository.getCategoryById.mockResolvedValue(null);

      await expect(aiService.forecastDemand(999, 30)).rejects.toEqual(
        new ApiError(404, 'Category not found')
      );
    });
  });

  describe('categorization', () => {
    it('returns a suggestion for an existing category', async () => {
      gemini.models.generateContent.mockResolvedValue({
        text: JSON.stringify({
          category_id: 1,
          category_name: 'Computer Science',
          confidence: 0.95,
          reason: 'The book covers programming.',
        }),
      });

      await expect(
        aiService.categorizeBook({
          title: 'Programming Basics',
          description: 'An introduction to programming.',
        })
      ).resolves.toEqual({
        category_id: 1,
        category_name: 'Computer Science',
        confidence: 0.95,
        reason: 'The book covers programming.',
      });
    });

    it('rejects an invalid Gemini category', async () => {
      gemini.models.generateContent.mockResolvedValue({
        text: JSON.stringify({
          category_id: 999,
          confidence: 0.9,
          reason: 'Unknown',
        }),
      });

      await expect(
        aiService.categorizeBook({
          title: 'Unknown',
          description: 'Unknown subject.',
        })
      ).rejects.toEqual(
        new ApiError(503, 'AI suggested an invalid library category')
      );
    });

    it('handles Gemini failure', async () => {
      gemini.models.generateContent.mockRejectedValue(
        new Error('Gemini unavailable')
      );

      await expect(
        aiService.categorizeBook({
          title: 'Programming',
          description: 'Programming fundamentals.',
        })
      ).rejects.toEqual(
        new ApiError(503, 'AI service is temporarily unavailable')
      );
    });

    it('handles invalid Gemini JSON', async () => {
      gemini.models.generateContent.mockResolvedValue({
        text: 'not json',
      });

      await expect(
        aiService.categorizeBook({
          title: 'Programming',
          description: 'Programming fundamentals.',
        })
      ).rejects.toEqual(new ApiError(503, 'AI returned an invalid response'));
    });
  });

  describe('chatbot', () => {
    it.each([
      ['greeting', 'Hello!', ['greeting'], []],
      [
        'African literature',
        'What books about African literature are available?',
        ['African literature'],
        ['Literature'],
      ],
      [
        'author',
        "Books written by Ngugi wa Thiong'o?",
        ['Ngugi wa Thiong\'o'],
        ['Ngugi wa Thiong\'o'],
      ],
      ['category', 'Show me Literature books.', ['Literature'], ['Literature']],
      ['technical', 'Books about computer networking?', ['networking'], ['networking']],
      ['general catalogue', 'What books are available in the library?', [], []],
    ])(
      'answers a %s question from catalogue records',
      async (_name, message, searchKeywords, authorNames) => {
        gemini.models.generateContent
          .mockResolvedValueOnce({
            text: JSON.stringify({
              search_keywords: searchKeywords,
              possible_book_titles: [],
              author_names: authorNames,
              category_name: searchKeywords.includes('Literature')
                ? 'Literature'
                : null,
              request_type: 'catalogue_search',
            }),
          })
          .mockResolvedValueOnce({ text: 'Grounded library response.' });
        aiRepository.getBooks.mockResolvedValue([book]);

        const result = await aiService.chatWithLibrary(message);

        expect(result).toEqual({
          conversation_id: null,
          message: 'Grounded library response.',
        });
        expect(aiRepository.getBooks).toHaveBeenCalled();
      }
    );

    it('does not broaden an unmatched query', async () => {
      gemini.models.generateContent
        .mockResolvedValueOnce({
          text: JSON.stringify({
            search_keywords: ['missing'],
            possible_book_titles: [],
            author_names: [],
            category_name: null,
            request_type: 'catalogue_search',
          }),
        })
        .mockResolvedValueOnce({ text: 'No matching books found.' });
      aiRepository.getBooks.mockResolvedValue([]);

      const result = await aiService.chatWithLibrary('missing topic');

      expect(result.message).toBe('No matching books found.');
      expect(aiRepository.getBooks).toHaveBeenCalledTimes(1);
    });

    it('returns a service error when Gemini fails', async () => {
      gemini.models.generateContent.mockRejectedValue(
        new Error('Gemini unavailable')
      );

      await expect(aiService.chatWithLibrary('Hello')).rejects.toEqual(
        new ApiError(503, 'AI service is temporarily unavailable')
      );
    });

    it('handles invalid Gemini JSON', async () => {
      gemini.models.generateContent
        .mockResolvedValueOnce({ text: 'not json' })
        .mockResolvedValueOnce({ text: 'Grounded response.' });
      aiRepository.getBooks.mockResolvedValue([]);

      const result = await aiService.chatWithLibrary('Hello');

      expect(result.message).toBe('Grounded response.');
    });
  });
});
