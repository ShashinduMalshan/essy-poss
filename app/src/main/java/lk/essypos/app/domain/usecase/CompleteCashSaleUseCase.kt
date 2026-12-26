package lk.essypos.app.domain.usecase

import javax.inject.Inject
import lk.essypos.app.domain.model.CompletedSaleReceipt
import lk.essypos.app.domain.model.PosResult
import lk.essypos.app.domain.repository.PosRepository

/**
 * Domain use case executing an atomic offline cash checkout.
 * Delegates to PosRepository.completeCashSale which runs inside a single SQLite IMMEDIATE transaction
 * with clientTransactionId idempotency protection.
 */
class CompleteCashSaleUseCase @Inject constructor(
    private val repository: PosRepository
) {
    suspend operator fun invoke(
        clientTransactionId: String,
        discountCents: Long,
        cashReceivedCents: Long
    ): PosResult<CompletedSaleReceipt> {
        return repository.completeCashSale(
            clientTransactionId = clientTransactionId,
            discountCents = discountCents,
            cashReceivedCents = cashReceivedCents
        )
    }
}
