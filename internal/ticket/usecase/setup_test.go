package usecase_test

import (
	"context"
	"os"
	"testing"

	"github.com/charmingruby/erebor/o11y/logging"
	"github.com/charmingruby/erebor/store/postgrex"
	"github.com/stretchr/testify/require"

	"github.com/charmingruby/lab/internal/ticket/client/notifier"
	"github.com/charmingruby/lab/internal/ticket/repository"
	"github.com/charmingruby/lab/internal/ticket/usecase"
)

func TestMain(m *testing.M) {
	logging.InitLogger()
	os.Exit(m.Run())
}

type testService struct {
	uc       *usecase.Usecase
	repo     *repository.TicketRepository
	notifier *notifier.Memory
}

func newTestService(t *testing.T) testService {
	t.Helper()

	db := postgrex.ConnectContainer(t, "lab_test", "db/migration")

	repo, err := repository.NewTicketRepository(db)
	require.NoError(t, err)

	ntf := notifier.NewMemory()

	return testService{
		uc:       usecase.New(repo, repository.NewTransactionManager(db), ntf),
		repo:     repo,
		notifier: ntf,
	}
}

func createTicket(t *testing.T, uc *usecase.Usecase) string {
	t.Helper()

	output, err := uc.CreateTicket(context.Background(), usecase.CreateTicketInput{
		Title:       "Test Ticket",
		Description: "A description",
		Priority:    "low",
	})
	require.NoError(t, err)

	return output.ID
}
