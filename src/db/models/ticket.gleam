pub type Ticket {
  Ticket(id: Int, status: TicketStatus, manager_id: Int)
}

pub type TicketStatus {
  New
  InProgress
  Done
  Rejected
}
